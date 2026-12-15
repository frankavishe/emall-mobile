import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/app/shells/placeholder_tab.dart';
import 'package:mangimall_mobile/app/shells/sign_in_prompt.dart';
import 'package:mangimall_mobile/core/connectivity/connectivity_provider.dart';
import 'package:mangimall_mobile/features/auth/domain/app_mode.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/app_mode_provider.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/profile/presentation/account_screen.dart';

import '../helpers/auth_fixtures.dart';
import '../helpers/catalog_fakes.dart';

class _FixedAuth extends AuthController {
  _FixedAuth(this.initial);
  final AuthState initial;

  @override
  Future<AuthState> build() async => initial;
}

void main() {
  group('SignInPrompt', () {
    late List<String> pushed;

    Future<void> pump(WidgetTester tester) async {
      pushed = [];
      final router = GoRouter(
        initialLocation: '/shop/orders',
        routes: [
          GoRoute(
            path: '/shop/orders',
            builder: (_, _) => const SignInPrompt(
              icon: Icons.receipt_long_outlined,
              title: 'Orders',
              message: 'Sign in to see your orders',
              fromPath: Routes.shopOrders,
            ),
          ),
          GoRoute(
            path: Routes.signIn,
            builder: (_, state) {
              pushed.add(state.uri.toString());
              return const Text('SIGN IN PAGE');
            },
          ),
          GoRoute(
            path: Routes.register,
            builder: (_, state) {
              pushed.add(state.uri.toString());
              return const Text('REGISTER PAGE');
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the message', (tester) async {
      await pump(tester);
      expect(find.text('Sign in to see your orders'), findsOneWidget);
    });

    testWidgets('"Sign in" goes to /sign-in with from', (tester) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('SIGN IN PAGE'), findsOneWidget);
      expect(pushed.single, '/sign-in?from=/shop/orders');
    });

    testWidgets('"Create account" goes to /register', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(pushed.single, '/register');
    });
  });

  group('guest-aware tabs in the router', () {
    Future<void> pumpApp(
      WidgetTester tester,
      AuthState auth,
      String tab,
    ) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FixedAuth(auth)),
          ...catalogOverrides(),
          connectivityChangesProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.future);
      container.read(appModeProvider.notifier).set(AppMode.shopper);
      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      router.go(tab);
      await tester.pumpAndSettle();
    }

    const guest = AuthState.unauthenticated();
    final customer = AuthState.authenticated(userWith([UserRole.customer]));

    for (final (tab, message) in [
      (Routes.shopCart, 'Sign in to use your cart'),
      (Routes.shopOrders, 'Sign in to see your orders'),
      (Routes.shopAccount, 'Sign in or create an account'),
    ]) {
      testWidgets('guest $tab shows the prompt', (tester) async {
        await pumpApp(tester, guest, tab);
        expect(find.byType(SignInPrompt), findsOneWidget);
        expect(find.text(message), findsOneWidget);
      });
    }

    testWidgets('signed-in Cart and Orders show the placeholder', (
      tester,
    ) async {
      await pumpApp(tester, customer, Routes.shopOrders);
      expect(find.byType(SignInPrompt), findsNothing);
      expect(find.byType(PlaceholderTab), findsOneWidget);
    });

    testWidgets('signed-in Account shows AccountScreen', (tester) async {
      await pumpApp(tester, customer, Routes.shopAccount);
      expect(find.byType(SignInPrompt), findsNothing);
      expect(find.byType(AccountScreen), findsOneWidget);
    });
  });
}
