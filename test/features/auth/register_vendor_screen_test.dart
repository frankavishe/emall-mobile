import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/register_vendor_screen.dart';

import '../../helpers/auth_fixtures.dart';

typedef VendorCall = ({
  String name,
  String email,
  String password,
  String shopName,
  BusinessType businessType,
});

/// Records registerVendor calls; throws [error] if set, otherwise signs in
/// as a vendor and returns [wasUpgrade].
class FakeAuthController extends AuthController {
  final calls = <VendorCall>[];
  ApiException? error;
  bool wasUpgrade = false;

  @override
  Future<AuthState> build() async => const AuthState.unauthenticated();

  @override
  Future<bool> registerVendor({
    required String name,
    required String email,
    required String password,
    required String shopName,
    BusinessType businessType = BusinessType.goods,
  }) async {
    calls.add((
      name: name,
      email: email,
      password: password,
      shopName: shopName,
      businessType: businessType,
    ));
    if (error case final e?) throw e;
    state = AsyncData(AuthState.authenticated(
      userWith([UserRole.customer, UserRole.vendor], name: name.trim()),
    ));
    return wasUpgrade;
  }
}

void main() {
  late FakeAuthController fake;

  Future<void> pump(WidgetTester tester) async {
    fake = FakeAuthController();
    final router = GoRouter(
      initialLocation: Routes.registerVendor,
      routes: [
        GoRoute(
          path: Routes.registerVendor,
          builder: (_, _) => const RegisterVendorScreen(),
        ),
        GoRoute(
          path: Routes.signIn,
          builder: (_, _) => const Text('SIGN IN PAGE'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [authControllerProvider.overrideWith(() => fake)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder submit() => find.widgetWithText(FilledButton, 'Create shop');

  Future<void> fill(
    WidgetTester tester, {
    String shopName = "Ama's Shop",
    bool services = false,
  }) async {
    await tester.enterText(field('Name'), 'Ama Mensah');
    await tester.enterText(field('Email'), 'ama@example.com');
    await tester.enterText(field('Password'), 'longenough1');
    await tester.enterText(field('Shop name'), shopName);
    if (services) await tester.tap(find.text('Services'));
    await tester.ensureVisible(submit());
    await tester.tap(submit());
    await tester.pumpAndSettle();
  }

  testWidgets('the business type defaults to Goods', (tester) async {
    await pump(tester);
    final control = tester.widget<SegmentedButton<BusinessType>>(
      find.byKey(const Key('businessType')),
    );
    expect(control.selected, {BusinessType.goods});
    await fill(tester);
    expect(fake.calls.single.businessType, BusinessType.goods);
    expect(fake.calls.single.shopName, "Ama's Shop");
  });

  testWidgets('Services can be chosen', (tester) async {
    await pump(tester);
    await fill(tester, services: true);
    expect(fake.calls.single.businessType, BusinessType.services);
  });

  for (final (label, name) in [('empty', ''), ('blank', '   ')]) {
    testWidgets('$label shop name is rejected client-side', (tester) async {
      await pump(tester);
      await fill(tester, shopName: name);
      expect(find.text('Enter a shop name.'), findsOneWidget);
      expect(fake.calls, isEmpty);
    });
  }

  testWidgets('a shop name over 255 characters is rejected', (tester) async {
    await pump(tester);
    await fill(tester, shopName: 's' * 256);
    expect(
      find.text('Shop name must be 255 characters or fewer.'),
      findsOneWidget,
    );
    expect(fake.calls, isEmpty);
  });

  testWidgets('a server shop_name field error shows under Shop name',
      (tester) async {
    await pump(tester);
    fake.error = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 400,
      message: 'Please correct the highlighted fields.',
      fieldErrors: {
        'shop_name': ['A shop with this name already exists.'],
      },
    );
    await fill(tester);
    expect(find.text('A shop with this name already exists.'), findsOneWidget);
    expect(find.byKey(const Key('registerError')), findsNothing);
  });

  testWidgets('a 429 shows the throttled message (FR-036)', (tester) async {
    await pump(tester);
    fake.error = const ApiException(
      kind: ApiErrorKind.throttled,
      statusCode: 429,
      message: ApiException.throttledMessage,
    );
    await fill(tester);
    expect(find.text(ApiException.throttledMessage), findsOneWidget);
  });

  testWidgets('a 200 upgrade says the shop was added', (tester) async {
    await pump(tester);
    fake.wasUpgrade = true;
    await fill(tester);
    expect(find.text(RegisterVendorScreen.upgradeMessage), findsOneWidget);
  });

  testWidgets('a 201 new account shows no upgrade message', (tester) async {
    await pump(tester);
    await fill(tester);
    expect(fake.calls, hasLength(1));
    expect(find.text(RegisterVendorScreen.upgradeMessage), findsNothing);
  });
}
