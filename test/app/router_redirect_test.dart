import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/features/auth/domain/app_mode.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';

UserProfile _user(List<UserRole> roles) => UserProfile(
      id: 1,
      name: 'Ama',
      email: 'ama@example.com',
      role: roles.contains(UserRole.rider) ? UserRole.rider : UserRole.customer,
      roles: roles,
      dateJoined: DateTime.utc(2026),
    );

final customer = _user([UserRole.customer]);
final vendor = _user([UserRole.customer, UserRole.vendor]);
final rider = _user([UserRole.rider]);

String? go(AuthState auth, String location, {AppMode mode = AppMode.seller}) =>
    authRedirect(auth: auth, mode: mode, location: Uri.parse(location));

void main() {
  group('rule 1: unknown / offlineRestore -> /splash', () {
    for (final auth in const [AuthState.unknown(), AuthState.offlineRestore()]) {
      test('$auth', () {
        expect(go(auth, '/splash'), isNull);
        expect(go(auth, '/sign-in'), '/splash');
        expect(go(auth, '/shop/home'), '/splash');
      });
    }
  });

  test('rule 2: adminBlocked -> /admin-blocked', () {
    const auth = AuthState.adminBlocked();
    expect(go(auth, '/admin-blocked'), isNull);
    expect(go(auth, '/splash'), '/admin-blocked');
    expect(go(auth, '/sign-in'), '/admin-blocked');
    expect(go(auth, '/seller/home'), '/admin-blocked');
  });

  group('rule 3: unauthenticated', () {
    const auth = AuthState.unauthenticated();
    test('public auth routes are allowed', () {
      for (final p in [
        '/sign-in',
        '/register',
        '/register/customer',
        '/register/vendor',
        '/forgot-password',
        '/reset-password?email=a%40b.co',
      ]) {
        expect(go(auth, p), isNull, reason: p);
      }
    });
    test('everything else goes to /sign-in', () {
      for (final p in [
        '/splash',
        '/shop/home',
        '/seller/home',
        '/rider/home',
        '/verify-email',
        '/account/edit',
        '/admin-blocked',
      ]) {
        expect(go(auth, p), '/sign-in', reason: p);
      }
    });
    test('carries the reason and prefilled email', () {
      expect(
        go(const AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
            '/shop/home'),
        '/sign-in?reason=sessionEnded',
      );
      expect(
        go(
          const AuthState.unauthenticated(
            reason: UnauthReason.passwordReset,
            prefillEmail: 'a@b.co',
          ),
          '/splash',
        ),
        '/sign-in?reason=passwordReset&email=a%40b.co',
      );
      expect(
        go(const AuthState.unauthenticated(reason: UnauthReason.signedOut),
            '/shop/account'),
        '/sign-in',
      );
    });
  });

  group('rule 4: authenticated on an auth route or /splash -> role home', () {
    final table = <(UserProfile, AppMode, String)>[
      (customer, AppMode.seller, '/shop/home'),
      (customer, AppMode.shopper, '/shop/home'),
      (vendor, AppMode.seller, '/seller/home'),
      (vendor, AppMode.shopper, '/shop/home'),
      (rider, AppMode.seller, '/rider/home'),
      (rider, AppMode.shopper, '/rider/home'),
    ];
    for (final (user, mode, home) in table) {
      test('${user.roles} / ${mode.name} -> $home', () {
        final auth = AuthState.authenticated(user);
        for (final p in ['/splash', '/sign-in', '/register', '/admin-blocked']) {
          expect(go(auth, p, mode: mode), home, reason: p);
        }
        expect(go(auth, home, mode: mode), isNull);
      });
    }
  });

  group('rule 5: routes that do not fit the role or mode -> role home', () {
    // (user, mode, path, expected)
    final table = <(UserProfile, AppMode, String, String?)>[
      // customer: shop only
      (customer, AppMode.seller, '/shop/account', null),
      (customer, AppMode.seller, '/seller/home', '/shop/home'),
      (customer, AppMode.shopper, '/rider/home', '/shop/home'),
      // vendor in seller mode: seller only
      (vendor, AppMode.seller, '/seller/account', null),
      (vendor, AppMode.seller, '/shop/home', '/seller/home'),
      (vendor, AppMode.seller, '/rider/home', '/seller/home'),
      // vendor in shopper mode: shop only
      (vendor, AppMode.shopper, '/shop/cart', null),
      (vendor, AppMode.shopper, '/seller/home', '/shop/home'),
      // rider: rider only
      (rider, AppMode.seller, '/rider/account', null),
      (rider, AppMode.seller, '/shop/home', '/rider/home'),
      (rider, AppMode.shopper, '/seller/home', '/rider/home'),
      // shared authenticated routes
      (customer, AppMode.shopper, '/verify-email', null),
      (vendor, AppMode.seller, '/account/edit', null),
      (rider, AppMode.seller, '/verify-email', null),
      // unknown path
      (customer, AppMode.shopper, '/nope', '/shop/home'),
    ];
    for (final (user, mode, path, expected) in table) {
      test('${user.roles} / ${mode.name} at $path -> $expected', () {
        expect(go(AuthState.authenticated(user), path, mode: mode), expected);
      });
    }
  });
}
