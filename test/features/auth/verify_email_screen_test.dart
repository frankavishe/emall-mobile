import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/verify_email_screen.dart';

import '../../helpers/auth_fixtures.dart';

/// Signed in as an unverified customer. Records calls; throws the scripted
/// errors, otherwise marks the user verified.
class FakeAuthController extends AuthController {
  final codes = <String>[];
  int resendCalls = 0;
  ApiException? confirmError;
  ApiException? resendError;

  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(userWith([UserRole.customer]));

  @override
  Future<void> confirmVerification(String code) async {
    codes.add(code);
    if (confirmError case final e?) throw e;
    final user = (state.requireValue as AuthAuthenticated).user;
    state = AsyncData(
      AuthState.authenticated(user.copyWith(isEmailVerified: true)),
    );
  }

  @override
  Future<void> requestVerification() async {
    resendCalls++;
    if (resendError case final e?) throw e;
  }
}

/// T063 / quickstart V14.
void main() {
  late FakeAuthController fake;

  Future<void> pump(WidgetTester tester) async {
    fake = FakeAuthController();
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(Routes.verifyEmail),
              child: const Text('HOME PAGE'),
            ),
          ),
        ),
        GoRoute(
          path: Routes.verifyEmail,
          builder: (_, _) => const VerifyEmailScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [authControllerProvider.overrideWith(() => fake)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HOME PAGE'));
    await tester.pumpAndSettle();
  }

  Finder codeField() => find.widgetWithText(TextFormField, 'Code');
  Finder verify() => find.widgetWithText(FilledButton, 'Verify');
  Finder resend() => find.byKey(const Key('resendCode'));
  bool resendEnabled(WidgetTester tester) =>
      tester.widget<TextButton>(resend()).onPressed != null;

  Future<void> submit(WidgetTester tester, String code) async {
    await tester.enterText(codeField(), code);
    await tester.tap(verify());
    await tester.pumpAndSettle();
  }

  testWidgets('shows the email the code was sent to', (tester) async {
    await pump(tester);
    expect(
      find.text('We sent a 6-digit code to ama@example.com.'),
      findsOneWidget,
    );
  });

  testWidgets('fewer than 6 digits is rejected without a call',
      (tester) async {
    await pump(tester);
    await submit(tester, '12345');
    expect(find.text('Enter the 6-digit code.'), findsOneWidget);
    expect(fake.codes, isEmpty);
  });

  testWidgets('non-digits are filtered and the length capped at 6',
      (tester) async {
    await pump(tester);
    await submit(tester, '12a3-4 56789');
    expect(fake.codes, ['123456']);
  });

  test('the code formatters keep only 6 digits from a paste', () {
    var value = const TextEditingValue(text: '123 456');
    for (final f in codeInputFormatters) {
      value = f.formatEditUpdate(TextEditingValue.empty, value);
    }
    expect(value.text, '123456');
    expect(validateCode('123456'), isNull);
    expect(validateCode('12345a'), isNotNull);
  });

  testWidgets('a 400 shows the generic invalid-code message', (tester) async {
    await pump(tester);
    fake.confirmError = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 400,
      message: AuthController.invalidCodeMessage,
    );
    await submit(tester, '123456');
    expect(find.text('This code is invalid or has expired.'), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  });

  testWidgets('success (including "already verified") shows Email verified '
      'and returns', (tester) async {
    await pump(tester);
    await submit(tester, '123456');
    expect(find.text(VerifyEmailScreen.successMessage), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('Resend is disabled for 60 s with a countdown', (tester) async {
    await pump(tester);
    expect(resendEnabled(tester), isTrue);

    await tester.tap(resend());
    await tester.pump();
    expect(fake.resendCalls, 1);
    expect(find.text('Resend code in 60s'), findsOneWidget);
    expect(resendEnabled(tester), isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resend code in 59s'), findsOneWidget);

    for (var i = 0; i < 59; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Resend code'), findsOneWidget);
    expect(resendEnabled(tester), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('a 429 shows the throttled message and starts no cooldown',
      (tester) async {
    await pump(tester);
    fake.resendError = const ApiException(
      kind: ApiErrorKind.throttled,
      statusCode: 429,
      message: ApiException.throttledMessage,
    );
    await tester.tap(resend());
    await tester.pumpAndSettle();
    expect(find.text(ApiException.throttledMessage), findsOneWidget);
    expect(resendEnabled(tester), isTrue);
  });

  testWidgets('a 429 on Verify shows the throttled message', (tester) async {
    await pump(tester);
    fake.confirmError = const ApiException(
      kind: ApiErrorKind.throttled,
      statusCode: 429,
      message: ApiException.throttledMessage,
    );
    await submit(tester, '123456');
    expect(find.text(ApiException.throttledMessage), findsOneWidget);
  });
}
