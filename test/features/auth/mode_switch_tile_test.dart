import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/features/auth/domain/app_mode.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/app_mode_provider.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/mode_switch_tile.dart';

import '../../helpers/auth_fixtures.dart';

class SignedInController extends AuthController {
  SignedInController(this.user);

  final UserProfile user;

  @override
  Future<AuthState> build() async => AuthState.authenticated(user);
}

/// T062 / quickstart V19: vendors move between Seller and Shop modes.
void main() {
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, UserProfile user) async {
    Widget page(String label) => Scaffold(
          body: Column(children: [Text(label), const ModeSwitchTile()]),
        );
    final router = GoRouter(
      initialLocation: Routes.sellerAccount,
      routes: [
        GoRoute(
          path: Routes.sellerAccount,
          builder: (_, _) => page('SELLER ACCOUNT'),
        ),
        GoRoute(path: Routes.shopHome, builder: (_, _) => page('SHOP HOME')),
        GoRoute(
          path: Routes.sellerHome,
          builder: (_, _) => page('SELLER HOME'),
        ),
      ],
    );
    addTearDown(router.dispose);
    container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(() => SignedInController(user)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('is hidden for customers', (tester) async {
    await pump(tester, userWith([UserRole.customer]));
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('vendors switch to shopping and back to selling',
      (tester) async {
    await pump(tester, userWith([UserRole.customer, UserRole.vendor]));
    expect(find.text('Switch to shopping'), findsOneWidget);

    await tester.tap(find.text('Switch to shopping'));
    await tester.pumpAndSettle();
    expect(container.read(appModeProvider), AppMode.shopper);
    expect(find.text('SHOP HOME'), findsOneWidget);
    expect(find.text('Switch to selling'), findsOneWidget);

    await tester.tap(find.text('Switch to selling'));
    await tester.pumpAndSettle();
    expect(container.read(appModeProvider), AppMode.seller);
    expect(find.text('SELLER HOME'), findsOneWidget);
  });
}
