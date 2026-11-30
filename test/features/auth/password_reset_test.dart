import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/core/network/auth_interceptor.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mangimall_mobile/features/auth/data/auth_api.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/forgot_password_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/reset_password_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/auth_fixtures.dart';

class MockAuthApi extends Mock implements AuthApi {}

class MockTokenStore extends Mock implements TokenStore {}

/// T066 / quickstart V15.
void main() {
  late MockAuthRepository repo;
  late GoRouter router;

  Future<void> pump(WidgetTester tester, String initial) async {
    router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: Routes.forgotPassword,
          builder: (_, s) =>
              ForgotPasswordScreen(email: s.uri.queryParameters['email']),
        ),
        GoRoute(
          path: Routes.resetPassword,
          builder: (_, s) =>
              ResetPasswordScreen(email: s.uri.queryParameters['email']),
        ),
        GoRoute(
          path: Routes.signIn,
          builder: (_, s) => Text('SIGN IN ${s.uri}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() => repo = MockAuthRepository());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('forgot password (request)', () {
    Future<void> request(WidgetTester tester, String email) async {
      await tester.enterText(field('Email'), email);
      await tester.tap(find.widgetWithText(FilledButton, 'Send reset code'));
      await tester.pumpAndSettle();
    }

    testWidgets('success shows the neutral message and links to the code step',
        (tester) async {
      when(() => repo.requestPasswordReset(any())).thenAnswer((_) async {});
      await pump(tester, Routes.forgotPassword);
      await request(tester, '  ama@example.com ');

      verify(() => repo.requestPasswordReset('ama@example.com')).called(1);
      expect(find.text(ForgotPasswordScreen.sentMessage), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Enter code'));
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      // The email travelled in the query string and is shown, not asked for.
      expect(
        find.textContaining('Enter the code sent to ama@example.com'),
        findsOneWidget,
      );
      expect(field('Email'), findsNothing);
    });

    testWidgets('a server error shows the identical message', (tester) async {
      when(() => repo.requestPasswordReset(any()))
          .thenThrow(apiError(ApiErrorKind.validation, status: 400));
      await pump(tester, Routes.forgotPassword);
      await request(tester, 'nobody@example.com');
      expect(find.text(ForgotPasswordScreen.sentMessage), findsOneWidget);
    });

    testWidgets('a 429 shows the throttled message instead', (tester) async {
      when(() => repo.requestPasswordReset(any())).thenThrow(apiError(
        ApiErrorKind.throttled,
        status: 429,
        message: ApiException.throttledMessage,
      ));
      await pump(tester, Routes.forgotPassword);
      await request(tester, 'ama@example.com');
      expect(find.text(ApiException.throttledMessage), findsOneWidget);
      expect(find.text(ForgotPasswordScreen.sentMessage), findsNothing);
    });

    testWidgets('an invalid email is rejected without a call', (tester) async {
      await pump(tester, Routes.forgotPassword);
      await request(tester, 'not-an-email');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      verifyNever(() => repo.requestPasswordReset(any()));
    });
  });

  group('reset password (confirm)', () {
    const resetUrl = '/reset-password?email=ama%40example.com';

    void stubConfirm(Future<void> Function() answer) => when(
          () => repo.confirmPasswordReset(
            email: any(named: 'email'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
          ),
        ).thenAnswer((_) => answer());

    Future<void> confirm(
      WidgetTester tester, {
      String code = '123456',
      String password = 'NewPassw0rd!',
      String? repeat,
    }) async {
      await tester.enterText(field('Code'), code);
      await tester.enterText(field('New password'), password);
      await tester.enterText(field('Confirm password'), repeat ?? password);
      final button = find.widgetWithText(FilledButton, 'Reset password');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('success routes to sign-in with reason and email',
        (tester) async {
      stubConfirm(() async {});
      await pump(tester, resetUrl);
      expect(
        find.textContaining('Enter the code sent to ama@example.com'),
        findsOneWidget,
      );
      await confirm(tester);

      verify(() => repo.confirmPasswordReset(
            email: 'ama@example.com',
            code: '123456',
            newPassword: 'NewPassw0rd!',
          )).called(1);
      expect(
        find.text('SIGN IN /sign-in?reason=passwordReset'
            '&email=ama%40example.com'),
        findsOneWidget,
      );
    });

    testWidgets('a 400 detail shows the generic invalid-code message',
        (tester) async {
      stubConfirm(() async => throw const ApiException(
            kind: ApiErrorKind.validation,
            statusCode: 400,
            message: 'Invalid or expired code.',
          ));
      await pump(tester, resetUrl);
      await confirm(tester);
      expect(find.text(AuthController.invalidCodeMessage), findsOneWidget);
    });

    testWidgets('a new_password field error shows under New password',
        (tester) async {
      stubConfirm(() async => throw const ApiException(
            kind: ApiErrorKind.validation,
            statusCode: 400,
            message: 'This password is too common.',
            fieldErrors: {
              'new_password': ['This password is too common.'],
            },
          ));
      await pump(tester, resetUrl);
      await confirm(tester);
      expect(find.text('This password is too common.'), findsOneWidget);
      expect(find.byKey(const Key('resetError')), findsNothing);
    });

    testWidgets('the code must be exactly 6 digits', (tester) async {
      await pump(tester, resetUrl);
      await confirm(tester, code: '12345');
      expect(find.text('Enter the 6-digit code.'), findsOneWidget);
      verifyNever(() => repo.confirmPasswordReset(
            email: any(named: 'email'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
          ));
    });

    testWidgets('mismatched passwords are rejected', (tester) async {
      await pump(tester, resetUrl);
      await confirm(tester, repeat: 'Different1!');
      expect(find.text(ResetPasswordScreen.mismatchMessage), findsOneWidget);
      verifyNever(() => repo.confirmPasswordReset(
            email: any(named: 'email'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
          ));
    });

    testWidgets('without an email in the link, an email field is shown',
        (tester) async {
      await pump(tester, Routes.resetPassword);
      expect(field('Email'), findsOneWidget);
    });
  });

  group('repository (T067)', () {
    late MockAuthApi api;
    late AuthRepository realRepo;

    setUp(() {
      api = MockAuthApi();
      realRepo = AuthRepository(
        api: api,
        store: MockTokenStore(),
        tokens: AccessTokenHolder(),
      );
    });

    test('request trims the email', () async {
      when(() => api.requestPasswordReset(any())).thenAnswer((_) async => '');
      await realRepo.requestPasswordReset(' ama@example.com ');
      verify(() => api.requestPasswordReset('ama@example.com')).called(1);
    });

    test('confirm trims email and code, not the password', () async {
      when(() => api.confirmPasswordReset(
            email: any(named: 'email'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => '');
      await realRepo.confirmPasswordReset(
        email: ' ama@example.com',
        code: ' 123456 ',
        newPassword: ' pass word ',
      );
      verify(() => api.confirmPasswordReset(
            email: 'ama@example.com',
            code: '123456',
            newPassword: ' pass word ',
          )).called(1);
    });
  });
}
