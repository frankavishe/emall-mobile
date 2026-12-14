import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/sign_in_screen.dart';

/// Records login calls; each call returns [next] (or completes immediately).
class FakeAuthController extends AuthController {
  final calls = <(String, String)>[];
  Future<void> Function()? next;

  @override
  Future<AuthState> build() async => const AuthState.unauthenticated();

  @override
  Future<void> login(String email, String password) {
    calls.add((email, password));
    return next?.call() ?? Future.value();
  }

  int guestCalls = 0;

  @override
  void continueAsGuest() => guestCalls++;
}

void main() {
  late FakeAuthController fake;

  Future<void> pump(WidgetTester tester, {String location = '/sign-in'}) async {
    fake = FakeAuthController();
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: Routes.signIn,
          builder: (_, state) => SignInScreen(
            reason: UnauthReason.values
                .asNameMap()[state.uri.queryParameters['reason']],
            email: state.uri.queryParameters['email'],
          ),
        ),
        GoRoute(
          path: Routes.forgotPassword,
          builder: (_, _) => const Text('FORGOT PAGE'),
        ),
        GoRoute(
          path: Routes.register,
          builder: (_, _) => const Text('REGISTER PAGE'),
        ),
        GoRoute(
          path: Routes.shopHome,
          builder: (_, _) => const Text('HOME PAGE'),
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
  Finder signInButton() => find.widgetWithText(FilledButton, 'Sign in');

  testWidgets('empty email shows an inline error and makes no call',
      (tester) async {
    await pump(tester);
    await tester.tap(signInButton());
    await tester.pumpAndSettle();
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(fake.calls, isEmpty);
  });

  testWidgets('malformed email shows an inline error and makes no call',
      (tester) async {
    await pump(tester);
    await tester.enterText(field('Email'), 'not-an-email');
    await tester.enterText(field('Password'), 'secret');
    await tester.tap(signInButton());
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(fake.calls, isEmpty);
  });

  testWidgets('a generic 401 error is shown', (tester) async {
    await pump(tester);
    fake.next = () async => throw const ApiException(
          kind: ApiErrorKind.unauthorized,
          statusCode: 401,
          message: AuthController.invalidCredentialsMessage,
        );
    await tester.enterText(field('Email'), 'ama@example.com');
    await tester.enterText(field('Password'), 'wrong');
    await tester.tap(signInButton());
    await tester.pumpAndSettle();
    expect(fake.calls, [('ama@example.com', 'wrong')]);
    expect(find.text('Invalid email or password.'), findsOneWidget);
  });

  testWidgets('a blocked-account 403 shows the server detail (T075)',
      (tester) async {
    const blocked = 'This account has been blocked. Contact support.';
    await pump(tester);
    fake.next = () async => throw const ApiException(
          kind: ApiErrorKind.forbidden,
          statusCode: 403,
          message: blocked,
        );
    await tester.enterText(field('Email'), 'ama@example.com');
    await tester.enterText(field('Password'), 'pw');
    await tester.tap(signInButton());
    await tester.pumpAndSettle();
    expect(find.text(blocked), findsOneWidget);
    expect(find.text('Invalid email or password.'), findsNothing);
  });

  testWidgets('a 429 shows the throttled message (FR-036)', (tester) async {
    await pump(tester);
    fake.next = () async => throw const ApiException(
          kind: ApiErrorKind.throttled,
          statusCode: 429,
          message: ApiException.throttledMessage,
        );
    await tester.enterText(field('Email'), 'ama@example.com');
    await tester.enterText(field('Password'), 'pw');
    await tester.tap(signInButton());
    await tester.pumpAndSettle();
    expect(find.text(ApiException.throttledMessage), findsOneWidget);
  });

  testWidgets('the button shows loading and blocks double taps',
      (tester) async {
    await pump(tester);
    final pending = Completer<void>();
    fake.next = () => pending.future;
    await tester.enterText(field('Email'), 'ama@example.com');
    await tester.enterText(field('Password'), 'pw');
    await tester.tap(signInButton());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(fake.calls, hasLength(1));

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('"Forgot password?" navigates', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('FORGOT PAGE'), findsOneWidget);
  });

  testWidgets('"Create account" navigates', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('REGISTER PAGE'), findsOneWidget);
  });

  testWidgets('shows the session-ended banner and prefills the email',
      (tester) async {
    await pump(
      tester,
      location: '/sign-in?reason=sessionEnded&email=ama%40example.com',
    );
    expect(find.text(SignInScreen.sessionEndedMessage), findsOneWidget);
    expect(find.text('ama@example.com'), findsOneWidget);
  });

  testWidgets('"Browse without signing in" continues as a guest to Home',
      (tester) async {
    await pump(tester, location: '/sign-in?reason=sessionEnded');
    final browse = find.text(SignInScreen.browseAsGuestLabel);
    await tester.ensureVisible(browse);
    await tester.tap(browse);
    await tester.pumpAndSettle();
    expect(fake.guestCalls, 1);
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('a from parameter does not change the form', (tester) async {
    await pump(tester, location: '/sign-in?from=/shop/orders');
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text(SignInScreen.sessionEndedMessage), findsNothing);
  });
}
