import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/app_mode.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/auth/domain/user_profile.dart';
import '../features/auth/presentation/app_mode_provider.dart';
import '../features/auth/presentation/admin_blocked_screen.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/register_choice_screen.dart';
import '../features/auth/presentation/register_customer_screen.dart';
import '../features/auth/presentation/register_vendor_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/catalog/presentation/category_products_screen.dart';
import '../features/catalog/presentation/home_screen.dart';
import '../features/catalog/presentation/image_viewer.dart';
import '../features/catalog/presentation/product_screen.dart';
import '../features/catalog/presentation/search_screen.dart';
import '../features/profile/presentation/account_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/vendor_status/presentation/vendor_home_screen.dart';
import 'shells/customer_shell.dart';
import 'shells/placeholder_tab.dart';
import 'shells/rider_shell.dart';
import 'shells/sign_in_prompt.dart';
import 'shells/vendor_shell.dart';

/// Route paths (contracts/navigation.md).
abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const register = '/register';
  static const registerCustomer = '/register/customer';
  static const registerVendor = '/register/vendor';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const adminBlocked = '/admin-blocked';
  static const verifyEmail = '/verify-email';
  static const accountEdit = '/account/edit';

  static const shopHome = '/shop/home';
  static const shopCategories = '/shop/categories';
  static const shopCart = '/shop/cart';
  static const shopOrders = '/shop/orders';
  static const shopAccount = '/shop/account';
  static const sellerHome = '/seller/home';
  static const sellerAccount = '/seller/account';
  static const riderHome = '/rider/home';
  static const riderAccount = '/rider/account';

  // Catalog (002 contracts/navigation.md): top-level, pushed above the shell.
  static const search = '/search';
  static String searchInCategory(String slug) =>
      Uri(path: search, queryParameters: {'category': slug}).toString();
  static const shops = '/shops';
  static String productPath(int id) => '/products/$id';
  static String productImagesPath(int id, {int index = 0}) =>
      '/products/$id/images?i=$index';
  static String shopPath(int id) => '/shops/$id';
  static String categoryPath(String slug, {String? name}) => Uri(
        path: '/categories/$slug',
        queryParameters: name == null ? null : {'name': name},
      ).toString();

  /// Routes a signed-out user may visit.
  static const publicAuth = {
    signIn,
    register,
    registerCustomer,
    registerVendor,
    forgotPassword,
    resetPassword,
  };

  /// The customer shell's tabs, which guests may also open.
  static const shopTabs = {
    shopHome,
    shopCategories,
    shopCart,
    shopOrders,
    shopAccount,
  };
}

/// The home route for a signed-in [user] in [mode].
String homeFor(UserProfile user, AppMode mode) {
  if (user.isRider) return Routes.riderHome;
  if (user.isVendor && mode == AppMode.seller) return Routes.sellerHome;
  return Routes.shopHome;
}

bool _under(String path, String prefix) =>
    path == prefix || path.startsWith('$prefix/');

/// `/categories/*`, `/search`, `/products/*`, `/shops` and `/shops/*`.
bool _isCatalogDetail(String path) =>
    path.startsWith('/categories/') ||
    path == Routes.search ||
    path.startsWith('/products/') ||
    _under(path, Routes.shops);

/// The public catalog routes (navigation.md `Routes.publicCatalog`), which a
/// guest may visit.
bool isPublicCatalog(String path) =>
    Routes.shopTabs.contains(path) || _isCatalogDetail(path);

/// Whether [path] is a route a `from` parameter may point at.
bool _isKnownTarget(String path) =>
    isPublicCatalog(path) ||
    _under(path, '/seller') ||
    _under(path, '/rider') ||
    path == Routes.verifyEmail ||
    path == Routes.accountEdit;

/// A `from` value made safe: a relative path (starting with `/`, not `//`)
/// to a known route, or null. Anything else is dropped.
String? safeFrom(String? raw) {
  if (raw == null || !raw.startsWith('/') || raw.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (!_isKnownTarget(uri.path)) return null;
  return uri.toString();
}

/// Whether a signed-in [user] in [mode] may stay on [path] (rule 5).
bool _fits(String path, UserProfile user, AppMode mode) {
  if (path == Routes.verifyEmail || path == Routes.accountEdit) return true;
  if (_under(path, '/rider')) return user.isRider;
  if (_under(path, '/seller')) {
    return !user.isRider && user.isVendor && mode == AppMode.seller;
  }
  if (_under(path, '/shop') || _isCatalogDetail(path)) {
    return !user.isRider && (!user.isVendor || mode == AppMode.shopper);
  }
  return false;
}

/// The navigation guard from contracts/navigation.md (002 version), as a
/// pure function. Returns the location to redirect to, or null to stay on
/// [location]. Guards are UX only; the server enforces every permission.
String? authRedirect({
  required AuthState auth,
  required AppMode mode,
  required Uri location,
}) {
  final path = location.path;
  final from = safeFrom(location.queryParameters['from']);
  String? goTo(String target) => target == path ? null : target;

  switch (auth) {
    // Rule 1: the splash keeps where the user was going in `from`.
    case AuthUnknown() || AuthOfflineRestore():
      if (path == Routes.splash) return null;
      final carry = safeFrom(location.toString());
      return Uri(
        path: Routes.splash,
        queryParameters: carry == null ? null : {'from': carry},
      ).toString();
    // Rule 2
    case AuthAdminBlocked():
      return goTo(Routes.adminBlocked);
    // Rule 3: guests browse the catalog.
    case AuthUnauthenticated(:final reason, :final prefillEmail):
      // 3.1
      if (Routes.publicAuth.contains(path)) return null;
      // 3.2: an ended session still explains itself on Sign in.
      if (reason == UnauthReason.sessionEnded ||
          reason == UnauthReason.passwordReset) {
        return Uri(
          path: Routes.signIn,
          queryParameters: {
            'reason': reason.name,
            if (prefillEmail != null && prefillEmail.isNotEmpty)
              'email': prefillEmail,
          },
        ).toString();
      }
      // 3.3
      if (isPublicCatalog(path)) return null;
      // 3.4
      if (path == Routes.splash &&
          from != null &&
          isPublicCatalog(Uri.parse(from).path)) {
        return from;
      }
      // 3.5
      return goTo(Routes.shopHome);
    // Rules 4 and 5
    case AuthAuthenticated(:final user):
      if (_fits(path, user, mode)) return null;
      // Rule 4: back to `from` after signing in, if it fits.
      final onEntry = path == Routes.splash || Routes.publicAuth.contains(path);
      if (onEntry && from != null && _fits(Uri.parse(from).path, user, mode)) {
        return from;
      }
      return goTo(homeFor(user, mode));
  }
}

/// Bridges Riverpod state changes to go_router's `refreshListenable`.
///
/// Only changes that can affect [authRedirect] trigger a refresh. A profile
/// edit or email verification replaces the signed-in user too, and a
/// refresh then would re-apply the location from before an in-flight
/// `pop()`, leaving pushed screens like Edit profile stuck open.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(
      authControllerProvider.select((s) => routeKeyOf(s.value)),
      (_, _) => notifyListeners(),
    );
    ref.listen(appModeProvider, (_, _) => notifyListeners());
  }
}

/// The parts of [auth] that [authRedirect] reads. For a signed-in user that
/// is who they are and which shell they belong in, not their name or photo.
Object? routeKeyOf(AuthState? auth) => switch (auth) {
      AuthAuthenticated(:final user) => (
          user.id,
          user.isRider,
          user.isVendor,
          user.isAdmin,
        ),
      _ => auth,
    };

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      auth: ref.read(authControllerProvider).value ?? const AuthState.unknown(),
      mode: ref.read(appModeProvider),
      location: state.uri,
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return SignInScreen(
            reason: UnauthReason.values.asNameMap()[q['reason']],
            email: q['email'],
          );
        },
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterChoiceScreen(),
      ),
      GoRoute(
        path: Routes.registerCustomer,
        builder: (context, state) => const RegisterCustomerScreen(),
      ),
      GoRoute(
        path: Routes.registerVendor,
        builder: (context, state) => const RegisterVendorScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) =>
            ForgotPasswordScreen(email: state.uri.queryParameters['email']),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (context, state) =>
            ResetPasswordScreen(email: state.uri.queryParameters['email']),
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: Routes.adminBlocked,
        builder: (context, state) => const AdminBlockedScreen(),
      ),
      GoRoute(
        path: Routes.accountEdit,
        builder: (context, state) => const EditProfileScreen(),
      ),
      // Catalog pages, top level above the shells (002 navigation.md).
      GoRoute(
        path: '/categories/:slug',
        builder: (context, state) => CategoryProductsScreen(
          slug: state.pathParameters['slug']!,
          name: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: '/products/:id',
        builder: (context, state) =>
            ProductScreen(id: int.tryParse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/products/:id/images',
        builder: (context, state) => ProductImagesRoute(
          id: int.tryParse(state.pathParameters['id']!),
          index: int.tryParse(state.uri.queryParameters['i'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: Routes.search,
        builder: (context, state) => SearchScreen(
          initialCategory: state.uri.queryParameters['category'],
        ),
      ),
      // Stub so Home's Shops action doesn't dead-end before US5 (T073).
      GoRoute(
        path: Routes.shops,
        builder: (context, state) => const PlaceholderTab(
          title: 'Shops',
          message: 'Shops arrive in a later update',
          icon: Icons.storefront_outlined,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            CustomerShell(navigationShell: shell),
        branches: [
          _tab(Routes.shopHome, const HomeScreen()),
          _tab(
            Routes.shopCategories,
            const PlaceholderTab(title: 'Categories'),
          ),
          _tab(
            Routes.shopCart,
            GuestAware(
              signedIn: (_) => const PlaceholderTab(title: 'Cart'),
              guest: (_) => const SignInPrompt(
                icon: Icons.shopping_cart_outlined,
                title: 'Cart',
                message: 'Sign in to use your cart',
                fromPath: Routes.shopCart,
              ),
            ),
          ),
          _tab(
            Routes.shopOrders,
            GuestAware(
              signedIn: (_) => const PlaceholderTab(title: 'Orders'),
              guest: (_) => const SignInPrompt(
                icon: Icons.receipt_long_outlined,
                title: 'Orders',
                message: 'Sign in to see your orders',
                fromPath: Routes.shopOrders,
              ),
            ),
          ),
          _tab(
            Routes.shopAccount,
            GuestAware(
              signedIn: (_) => const AccountScreen(),
              guest: (_) => const SignInPrompt(
                icon: Icons.person_outline,
                title: 'Account',
                message: 'Sign in or create an account',
                fromPath: Routes.shopAccount,
              ),
            ),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => VendorShell(navigationShell: shell),
        branches: [
          _tab(Routes.sellerHome, const VendorHomeScreen()),
          _tab(Routes.sellerAccount, const AccountScreen()),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => RiderShell(navigationShell: shell),
        branches: [
          _tab(
            Routes.riderHome,
            const PlaceholderTab(
              title: 'Deliveries',
              message: 'Deliveries arrive in a later update',
              icon: Icons.delivery_dining_outlined,
            ),
          ),
          _tab(Routes.riderAccount, const AccountScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen)],
    );
