import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/connectivity/connectivity_provider.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/catalog/presentation/home_screen.dart';

import '../helpers/auth_fixtures.dart';
import '../helpers/catalog_fakes.dart';

class _GuestAuth extends AuthController {
  @override
  Future<AuthState> build() async => const AuthState.unauthenticated();

  void signInAs(AuthState s) => state = AsyncData(s);
}

void main() {
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(_GuestAuth.new),
      ...catalogOverrides(),
      connectivityChangesProvider.overrideWith(
        (_) => const Stream<List<ConnectivityResult>>.empty(),
      ),
    ]);
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);
    final router = container.read(routerProvider);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  void signInAs(AuthState s) =>
      (container.read(authControllerProvider.notifier) as _GuestAuth)
          .signInAs(s);

  String location() => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();

  testWidgets('guest -> Account -> Sign in -> signed in returns to Account',
      (tester) async {
    await pumpApp(tester);
    expect(location(), '/shop/home');
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password?'), findsOneWidget);

    signInAs(AuthState.authenticated(userWith([UserRole.customer])));
    await tester.pumpAndSettle();
    expect(location(), '/shop/account');
    expect(find.text('Forgot password?'), findsNothing);
  });

  testWidgets('registering from the prompt lands on Home (no from)',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(location(), '/register');

    signInAs(AuthState.authenticated(userWith([UserRole.customer])));
    await tester.pumpAndSettle();
    expect(location(), '/shop/home');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('registering from Sign in returns to its from', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create account').last);
    await tester.tap(find.text('Create account').last);
    await tester.pumpAndSettle();

    signInAs(AuthState.authenticated(userWith([UserRole.customer])));
    await tester.pumpAndSettle();
    // Register was pushed above `/sign-in?from=/shop/account`.
    expect(location(), '/shop/account');
    expect(find.text('Create account'), findsNothing);
  });
}
