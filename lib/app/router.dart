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
import '../features/profile/presentation/account_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/vendor_status/presentation/vendor_home_screen.dart';
import 'shells/customer_shell.dart';
import 'shells/placeholder_tab.dart';
import 'shells/rider_shell.dart';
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

  /// Routes a signed-out user may visit.
  static const publicAuth = {
    signIn,
    register,
    registerCustomer,
    registerVendor,
    forgotPassword,
    resetPassword,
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

/// Whether a signed-in [user] in [mode] may stay on [path] (rule 5).
bool _fits(String path, UserProfile user, AppMode mode) {
  if (path == Routes.verifyEmail || path == Routes.accountEdit) return true;
  if (_under(path, '/rider')) return user.isRider;
  if (_under(path, '/seller')) {
    return !user.isRider && user.isVendor && mode == AppMode.seller;
  }
  if (_under(path, '/shop')) {
    return !user.isRider && (!user.isVendor || mode == AppMode.shopper);
  }
  return false;
}

/// The navigation guard from contracts/navigation.md, as a pure function.
/// Returns the location to redirect to, or null to stay on [location].
/// Guards are UX only; the server enforces every permission.
String? authRedirect({
  required AuthState auth,
  required AppMode mode,
  required Uri location,
}) {
  final path = location.path;
  String? goTo(String target) => target == path ? null : target;

  switch (auth) {
    // Rule 1
    case AuthUnknown() || AuthOfflineRestore():
      return goTo(Routes.splash);
    // Rule 2
    case AuthAdminBlocked():
      return goTo(Routes.adminBlocked);
    // Rule 3
    case AuthUnauthenticated(:final reason, :final prefillEmail):
      if (Routes.publicAuth.contains(path)) return null;
      final query = <String, String>{
        if (reason == UnauthReason.sessionEnded ||
            reason == UnauthReason.passwordReset)
          'reason': reason.name,
        if (prefillEmail != null && prefillEmail.isNotEmpty)
          'email': prefillEmail,
      };
      return Uri(
        path: Routes.signIn,
        queryParameters: query.isEmpty ? null : query,
      ).toString();
    // Rules 4 and 5
    case AuthAuthenticated(:final user):
      if (_fits(path, user, mode)) return null;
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            CustomerShell(navigationShell: shell),
        branches: [
          _tab(Routes.shopHome, const PlaceholderTab(title: 'Home')),
          _tab(
            Routes.shopCategories,
            const PlaceholderTab(title: 'Categories'),
          ),
          _tab(Routes.shopCart, const PlaceholderTab(title: 'Cart')),
          _tab(Routes.shopOrders, const PlaceholderTab(title: 'Orders')),
          _tab(Routes.shopAccount, const AccountScreen()),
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
