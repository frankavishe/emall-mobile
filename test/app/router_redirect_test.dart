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

/// The six columns of the navigation.md truth table.
typedef Column = ({String name, AuthState auth, AppMode mode, String home});

final columns = <Column>[
  (
    name: 'guest',
    auth: const AuthState.unauthenticated(),
    mode: AppMode.seller,
    home: '/shop/home',
  ),
  (
    name: 'guest (ended)',
    auth: const AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
    mode: AppMode.seller,
    home: '/sign-in?reason=sessionEnded',
  ),
  (
    name: 'customer',
    auth: AuthState.authenticated(customer),
    mode: AppMode.seller,
    home: '/shop/home',
  ),
  (
    name: 'vendor (shopper)',
    auth: AuthState.authenticated(vendor),
    mode: AppMode.shopper,
    home: '/shop/home',
  ),
  (
    name: 'vendor (seller)',
    auth: AuthState.authenticated(vendor),
    mode: AppMode.seller,
    home: '/seller/home',
  ),
  (
    name: 'rider',
    auth: AuthState.authenticated(rider),
    mode: AppMode.seller,
    home: '/rider/home',
  ),
];

const stay = '<stay>';
const home = '<H>';

void main() {
  group('rule 1: unknown / offlineRestore -> /splash, keeping from', () {
    for (final auth in const [
      AuthState.unknown(),
      AuthState.offlineRestore(),
    ]) {
      test('$auth', () {
        expect(go(auth, '/splash'), isNull);
        expect(go(auth, '/splash?from=%2Fproducts%2F7'), isNull);
        expect(go(auth, '/sign-in'), '/splash');
        expect(go(auth, '/shop/home'), '/splash?from=%2Fshop%2Fhome');
        expect(go(auth, '/products/7'), '/splash?from=%2Fproducts%2F7');
        expect(go(auth, '/shops/5'), '/splash?from=%2Fshops%2F5');
      });
    }
  });

  test('rule 2: adminBlocked -> /admin-blocked', () {
    const auth = AuthState.adminBlocked();
    expect(go(auth, '/admin-blocked'), isNull);
    expect(go(auth, '/splash'), '/admin-blocked');
    expect(go(auth, '/sign-in'), '/admin-blocked');
    expect(go(auth, '/seller/home'), '/admin-blocked');
    expect(go(auth, '/products/7'), '/admin-blocked');
  });

  group('truth table (navigation.md)', () {
    // path -> expected per column, in the order of [columns].
    final rows = <String, List<String>>{
      '/splash': [
        '/shop/home',
        '/sign-in?reason=sessionEnded',
        home,
        home,
        home,
        home,
      ],
      '/splash?from=/products/7': [
        '/products/7',
        '/sign-in?reason=sessionEnded',
        '/products/7',
        '/products/7',
        home,
        home,
      ],
      for (final p in [
        '/sign-in',
        '/register',
        '/register/customer',
        '/register/vendor',
        '/forgot-password',
        '/reset-password',
      ])
        p: [stay, stay, home, home, home, home],
      for (final p in [
        '/shop/home',
        '/shop/categories',
        '/shop/cart',
        '/shop/orders',
        '/shop/account',
        '/categories/phones',
        '/search',
        '/products/7',
        '/products/7/images',
        '/shops',
        '/shops/5',
      ])
        p: [stay, '/sign-in?reason=sessionEnded', stay, stay, home, home],
      '/seller/home': [
        '/shop/home',
        '/sign-in?reason=sessionEnded',
        home,
        home,
        stay,
        home,
      ],
      '/rider/home': [
        '/shop/home',
        '/sign-in?reason=sessionEnded',
        home,
        home,
        home,
        stay,
      ],
      for (final p in ['/verify-email', '/account/edit'])
        p: [
          '/shop/home',
          '/sign-in?reason=sessionEnded',
          stay,
          stay,
          stay,
          stay,
        ],
      '/admin-blocked': [
        '/shop/home',
        '/sign-in?reason=sessionEnded',
        home,
        home,
        home,
        home,
      ],
      '/nope': [
        '/shop/home',
        '/sign-in?reason=sessionEnded',
        home,
        home,
        home,
        home,
      ],
    };

    for (final MapEntry(key: path, value: expected) in rows.entries) {
      for (var i = 0; i < columns.length; i++) {
        final c = columns[i];
        test('$path as ${c.name}', () {
          final want = switch (expected[i]) {
            stay => null,
            home => c.home,
            final s => s,
          };
          expect(go(c.auth, path, mode: c.mode), want);
        });
      }
    }
  });

  group('rule 3: unauthenticated details', () {
    test('passwordReset carries the reason and prefilled email', () {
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
    });
    test('signedOut behaves like a guest', () {
      const auth = AuthState.unauthenticated(reason: UnauthReason.signedOut);
      expect(go(auth, '/shop/account'), isNull);
      expect(go(auth, '/splash'), '/shop/home');
      expect(go(auth, '/seller/home'), '/shop/home');
    });
    test('splash from a non-catalog route goes to Home', () {
      const auth = AuthState.unauthenticated();
      expect(go(auth, '/splash?from=%2Fseller%2Fhome'), '/shop/home');
      expect(go(auth, '/splash?from=%2Fverify-email'), '/shop/home');
    });
    test('reset-password keeps its email query', () {
      expect(
        go(const AuthState.unauthenticated(), '/reset-password?email=a%40b.co'),
        isNull,
      );
    });
  });

  group('rule 4: from after signing in', () {
    test('a from that fits is used', () {
      expect(
        go(AuthState.authenticated(customer), '/sign-in?from=/shop/orders'),
        '/shop/orders',
      );
      expect(
        go(
          AuthState.authenticated(vendor),
          '/sign-in?from=%2Fproducts%2F7',
          mode: AppMode.shopper,
        ),
        '/products/7',
      );
      expect(
        go(AuthState.authenticated(customer), '/splash?from=%2Fshops%2F5'),
        '/shops/5',
      );
    });
    test('a from that does not fit goes home', () {
      expect(
        go(AuthState.authenticated(vendor), '/sign-in?from=/shop/orders'),
        '/seller/home',
      );
      expect(
        go(AuthState.authenticated(rider), '/sign-in?from=/shop/orders'),
        '/rider/home',
      );
      expect(
        go(AuthState.authenticated(customer), '/sign-in?from=/seller/home'),
        '/shop/home',
      );
    });
    test('from is ignored outside the entry routes', () {
      expect(
        go(AuthState.authenticated(customer), '/shop/home?from=/shop/orders'),
        isNull,
      );
    });
  });

  group('safeFrom', () {
    test('accepts known relative paths', () {
      expect(safeFrom('/products/7'), '/products/7');
      expect(safeFrom('/shop/orders'), '/shop/orders');
      expect(
        safeFrom('/categories/phones?name=Phones'),
        '/categories/phones?name=Phones',
      );
      expect(safeFrom('/seller/home'), '/seller/home');
    });
    test('rejects anything else', () {
      for (final v in [
        null,
        '',
        '//evil.com',
        '//evil.com/products/7',
        'https://x',
        'https://mangimall.com/products/7',
        'products/7',
        '/nope',
        '/sign-in',
        '/splash',
      ]) {
        expect(safeFrom(v), isNull, reason: '$v');
      }
    });
    test('a guest is not sent to an unsafe from', () {
      const auth = AuthState.unauthenticated();
      expect(go(auth, '/splash?from=%2F%2Fevil.com'), '/shop/home');
      expect(go(auth, '/splash?from=https%3A%2F%2Fx'), '/shop/home');
    });
  });

  group('rule 5: routes that do not fit the role or mode -> role home', () {
    // (user, mode, path, expected)
    final table = <(UserProfile, AppMode, String, String?)>[
      (customer, AppMode.seller, '/shop/account', null),
      (customer, AppMode.seller, '/seller/home', '/shop/home'),
      (customer, AppMode.shopper, '/rider/home', '/shop/home'),
      (vendor, AppMode.seller, '/seller/account', null),
      (vendor, AppMode.seller, '/shop/home', '/seller/home'),
      (vendor, AppMode.seller, '/products/7', '/seller/home'),
      (vendor, AppMode.shopper, '/shop/cart', null),
      (vendor, AppMode.shopper, '/shops/5', null),
      (vendor, AppMode.shopper, '/seller/home', '/shop/home'),
      (rider, AppMode.seller, '/rider/account', null),
      (rider, AppMode.seller, '/shop/home', '/rider/home'),
      (rider, AppMode.seller, '/search', '/rider/home'),
      (rider, AppMode.shopper, '/seller/home', '/rider/home'),
      (customer, AppMode.shopper, '/verify-email', null),
      (vendor, AppMode.seller, '/account/edit', null),
      (rider, AppMode.seller, '/verify-email', null),
      (customer, AppMode.shopper, '/nope', '/shop/home'),
    ];
    for (final (user, mode, path, expected) in table) {
      test('${user.roles} / ${mode.name} at $path -> $expected', () {
        expect(go(AuthState.authenticated(user), path, mode: mode), expected);
      });
    }
  });

  test('route helpers', () {
    expect(Routes.productPath(7), '/products/7');
    expect(Routes.shopPath(5), '/shops/5');
    expect(
      Routes.categoryPath('phones', name: 'Phones & More'),
      '/categories/phones?name=Phones+%26+More',
    );
    expect(isPublicCatalog('/shops'), isTrue);
    expect(isPublicCatalog('/shop'), isFalse);
    expect(isPublicCatalog('/categories'), isFalse);
  });
}
