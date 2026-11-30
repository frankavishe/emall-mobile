import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/app_mode.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/auth/domain/user_profile.dart';
import '../features/auth/presentation/app_mode_provider.dart';
import '../features/auth/presentation/auth_controller.dart';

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
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
    ref.listen(appModeProvider, (_, _) => notifyListeners());
  }
}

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
      for (final (path, title) in _placeholderRoutes)
        GoRoute(
          path: path,
          builder: (context, state) => PlaceholderScreen(title: title),
        ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Every route in the contract. Story tasks swap these for real screens
/// (T045 and later).
const _placeholderRoutes = [
  (Routes.splash, 'MangiMall'),
  (Routes.signIn, 'Sign in'),
  (Routes.register, 'Create an account'),
  (Routes.registerCustomer, 'Shop on MangiMall'),
  (Routes.registerVendor, 'Sell on MangiMall'),
  (Routes.forgotPassword, 'Forgot password'),
  (Routes.resetPassword, 'Reset password'),
  (Routes.adminBlocked, 'Administration'),
  (Routes.verifyEmail, 'Verify email'),
  (Routes.accountEdit, 'Edit profile'),
  (Routes.shopHome, 'Home'),
  (Routes.shopCategories, 'Categories'),
  (Routes.shopCart, 'Cart'),
  (Routes.shopOrders, 'Orders'),
  (Routes.shopAccount, 'Account'),
  (Routes.sellerHome, 'Seller home'),
  (Routes.sellerAccount, 'Account'),
  (Routes.riderHome, 'Rider home'),
  (Routes.riderAccount, 'Account'),
];

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\n(coming in a later task)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
