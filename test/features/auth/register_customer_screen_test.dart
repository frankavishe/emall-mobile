import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/register_customer_screen.dart';

import '../../helpers/auth_fixtures.dart';

/// Records registerCustomer calls; throws [error] if set, otherwise signs in.
class FakeAuthController extends AuthController {
  final calls = <({String name, String email, String password})>[];
  ApiException? error;

  @override
  Future<AuthState> build() async => const AuthState.unauthenticated();

  @override
  Future<void> registerCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    calls.add((name: name, email: email, password: password));
    if (error case final e?) throw e;
    state = AsyncData(AuthState.authenticated(
      userWith([UserRole.customer], name: name.trim()),
    ));
  }
}

void main() {
  late FakeAuthController fake;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    fake = FakeAuthController();
    final router = GoRouter(
      initialLocation: Routes.registerCustomer,
      routes: [
        GoRoute(
          path: Routes.registerCustomer,
          builder: (_, _) => const RegisterCustomerScreen(),
        ),
        GoRoute(
          path: Routes.signIn,
          builder: (_, _) => const Text('SIGN IN PAGE'),
        ),
      ],
    );
    addTearDown(router.dispose);
    container = ProviderContainer(
      overrides: [authControllerProvider.overrideWith(() => fake)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder submit() => find.widgetWithText(FilledButton, 'Create account');

  Future<void> fill(
    WidgetTester tester, {
    String name = 'Ama Mensah',
    String email = 'ama@example.com',
    String password = 'longenough1',
  }) async {
    await tester.enterText(field('Name'), name);
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), password);
    await tester.tap(submit());
    await tester.pumpAndSettle();
  }

  for (final (label, name) in [('empty', ''), ('blank', '   ')]) {
    testWidgets('$label name is rejected client-side', (tester) async {
      await pump(tester);
      await fill(tester, name: name);
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(fake.calls, isEmpty);
    });
  }

  testWidgets('a name over 255 characters is rejected', (tester) async {
    await pump(tester);
    await fill(tester, name: 'a' * 256);
    expect(find.text('Name must be 255 characters or fewer.'), findsOneWidget);
    expect(fake.calls, isEmpty);
  });

  testWidgets('a password under 8 characters is rejected', (tester) async {
    await pump(tester);
    await fill(tester, password: 'short12');
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(fake.calls, isEmpty);
  });

  testWidgets('server field errors show under email and password',
      (tester) async {
    await pump(tester);
    fake.error = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 400,
      message: 'Please correct the highlighted fields.',
      fieldErrors: {
        'email': ['A user with this email already exists.'],
        'password': ['This password is too common.'],
      },
    );
    await fill(tester);
    expect(find.text('A user with this email already exists.'), findsOneWidget);
    expect(find.text('This password is too common.'), findsOneWidget);
    expect(find.byKey(const Key('registerError')), findsNothing);
  });

  testWidgets('a non-field error shows as a general message', (tester) async {
    await pump(tester);
    fake.error = const ApiException(
      kind: ApiErrorKind.server,
      statusCode: 500,
      message: ApiException.genericMessage,
    );
    await fill(tester);
    expect(find.byKey(const Key('registerError')), findsOneWidget);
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

  testWidgets('success sends the input and becomes authenticated',
      (tester) async {
    await pump(tester);
    // The screen only ref.reads the controller; keep it listened so the
    // state set by registerCustomer is observable here.
    container.listen(authControllerProvider, (_, _) {});
    await fill(tester, name: '  Ama Mensah ', email: ' ama@example.com ');
    expect(fake.calls, hasLength(1));
    expect(fake.calls.single.password, 'longenough1');
    final state = container.read(authControllerProvider).requireValue;
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).user.name, 'Ama Mensah');
  });

  testWidgets('the Sign in link goes to sign in', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('SIGN IN PAGE'), findsOneWidget);
  });
}
