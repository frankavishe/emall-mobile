// T078: automates the quickstart scenarios that need no human hands
// (V1–V4, V8–V15 partial, V18, V19). The tests share state and must run in
// order, in one `flutter test` invocation.
//
// Prerequisites: the local dev backend (quickstart.md section 1) with two
// seeded accounts sharing one password, `e2e-admin@example.com` (super admin)
// and `e2e-rider@example.com` (rider):
//
//   flutter test integration_test/auth_scenarios_test.dart \
//     --dart-define=ENV=dev --dart-define=E2E_SEED_PASSWORD=<password>
//
// The backend throttles login and register to 5/min per IP, so the order
// below spends at most 4 of each per minute and runs V18 last.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';

import 'helpers.dart';

const _seedPassword = String.fromEnvironment('E2E_SEED_PASSWORD');
const _adminEmail = 'e2e-admin@example.com';
const _riderEmail = 'e2e-rider@example.com';
const _apiBase = 'http://10.0.2.2:8000/api/';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final stamp = DateTime.now().millisecondsSinceEpoch;
  const password = 'E2e-pass-12345';
  final customerEmail = 'e2e+c$stamp@example.com';
  final skipSeed = _seedPassword.isEmpty
      ? 'needs --dart-define=E2E_SEED_PASSWORD (seeded admin and rider)'
      : null;

  // Distinctive wrong codes: the log audit (V20) greps logcat for them.
  const wrongVerifyCode = '914273';
  const wrongResetCode = '582614';

  String? adminAccess;
  Future<Dio> adminApi() async {
    final dio = Dio(BaseOptions(
      baseUrl: _apiBase,
      headers: {'X-Client': 'mobile'},
    ));
    adminAccess ??= ((await dio.post<Map<String, dynamic>>(
      'auth/login',
      data: {'email': _adminEmail, 'password': _seedPassword},
    ))
        .data!['access'] as String);
    dio.options.headers['Authorization'] = 'Bearer $adminAccess';
    return dio;
  }

  Future<int> pendingShopId(Dio dio, String name) async {
    final res = await dio.get<Map<String, dynamic>>(
      'admin/shops',
      queryParameters: {'status': 'PENDING'},
    );
    final shops = (res.data!['results'] as List).cast<Map<String, dynamic>>();
    return shops.firstWhere((s) => s['name'] == name)['id'] as int;
  }

  Future<void> resume(WidgetTester tester) async {
    // Step through every state so AppLifecycleListener sees a valid
    // background → foreground transition and fires onResume.
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      // No pump in between: frames are disabled while hidden/paused, so a
      // pump would wait forever.
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  Future<void> openRegister(WidgetTester tester, String choice) async {
    await tester.tap(find.text('Create account'));
    await waitFor(tester, find.text(choice));
    await tester.tap(find.text(choice));
    await waitFor(tester, field('Name'));
  }

  Future<void> registerVendor(
    WidgetTester tester,
    String shop,
    String tag,
  ) async {
    await openRegister(tester, 'Sell on MangiMall');
    await tester.enterText(field('Name'), 'E2E Vendor');
    await tester.enterText(field('Email'), 'e2e+v$tag$stamp@example.com');
    await tester.enterText(field('Password'), password);
    await tester.enterText(field('Shop name'), shop);
    await tapVisible(tester, find.text('Services').first);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Create shop'));
    await waitFor(tester, find.text('Pending approval'));
  }

  testWidgets('V1/V8: signed-out launch lands a guest on Home; storage is empty',
      (tester) async {
    await launchSignedOut(tester);
    expect(await TokenStore().readRefresh(), isNull);
    await launch(tester);
    // 002: a guest browses; Sign in is offered on the Account tab.
    await waitFor(tester, guestHome);
    expect(signInScreen, findsNothing);
    await tester.tap(find.text('Account').last);
    await waitFor(tester, guestAccountPrompt);
  });

  testWidgets('V4: wrong password shows the generic message', (tester) async {
    await launchSignedOut(tester);
    await signIn(tester, 'nobody+$stamp@example.com', 'Wrong-pass-123');
    await waitFor(tester, find.text('Invalid email or password.'));
  });

  testWidgets('V10: existing email and weak password map to fields',
      (tester) async {
    await launchSignedOut(tester);
    await openRegister(tester, 'Shop on MangiMall');
    await tester.enterText(field('Name'), 'E2E Dup');
    await tester.enterText(field('Email'), _riderEmail);
    await tester.enterText(field('Password'), password);
    final create = find.widgetWithText(FilledButton, 'Create account');
    await tapVisible(tester, create);
    await waitFor(
      tester,
      find.descendant(
        of: field('Email'),
        matching: find.textContaining('already exists'),
      ),
    );

    await tester.enterText(field('Email'), 'e2e+weak$stamp@example.com');
    await tester.enterText(field('Password'), '12345678');
    await tapVisible(tester, create);
    // Django's validators reject it server-side ("too common", "numeric").
    await waitFor(
      tester,
      find.descendant(
        of: field('Password'),
        matching: find.byWidgetPredicate(
          (w) => w is InputDecorator && w.decoration.errorText != null,
        ),
      ),
    );
  });

  testWidgets('V9/V14: register a customer, banner, wrong code is rejected',
      (tester) async {
    await launchSignedOut(tester);
    await openRegister(tester, 'Shop on MangiMall');
    await tester.enterText(field('Name'), 'E2E Customer');
    await tester.enterText(field('Email'), customerEmail);
    await tester.enterText(field('Password'), password);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Create account'));
    await waitFor(tester, find.text('Please verify your email address.'));

    await tester.tap(find.text('Verify'));
    await waitFor(tester, field('Code'));
    await tester.enterText(field('Code'), wrongVerifyCode);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Verify'));
    await waitFor(tester, find.byKey(const Key('verifyError')));
    // Resend starts the 60 s cooldown.
    await tapVisible(tester, find.byKey(const Key('resendCode')));
    await waitFor(tester, find.textContaining('Resend code in'));
  });

  testWidgets('V15: forgot password answers identically; wrong code fails',
      (tester) async {
    await launchSignedOut(tester);
    final messages = <String>[];
    for (final email in ['nobody+$stamp@example.com', customerEmail]) {
      await tester.tap(find.text('Forgot password?'));
      await waitFor(tester, field('Email'));
      await tester.enterText(field('Email'), email);
      await tapVisible(
          tester, find.widgetWithText(FilledButton, 'Send reset code'));
      await waitFor(tester, find.byKey(const Key('resetSent')));
      messages.add(
          tester.widget<Text>(find.byKey(const Key('resetSent'))).data ?? '');
      if (email != customerEmail) {
        await tester.tap(find.text('Back to sign in'));
        await waitFor(tester, signInButton);
      }
    }
    expect(messages[0], messages[1]);

    await tester.tap(find.text('Enter code'));
    await waitFor(tester, field('New password'));
    await tester.enterText(field('Code'), wrongResetCode);
    await tester.enterText(field('New password'), 'E2e-new-pass-98765');
    await tester.enterText(field('Confirm password'), 'E2e-new-pass-98765');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Reset password'));
    await waitFor(tester, find.byKey(const Key('resetError')));
  });

  testWidgets('V11/V19/V12: vendor pending, mode switch, approval on resume',
      (tester) async {
    await launchSignedOut(tester);
    final shop = 'E2E Approve $stamp';
    await registerVendor(tester, shop, 'a');
    expect(
      find.text('Your shop is awaiting approval by MangiMall.'),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == 'Locked'),
      findsNWidgets(3),
    );

    // V19: Seller → Shop tabs → Seller.
    await tester.tap(find.text('Account').last);
    await scrollTo(tester, find.text('Switch to shopping'));
    await tapVisible(tester, find.text('Switch to shopping'));
    await waitFor(tester, find.text('Home'));
    await tester.tap(find.text('Account').last);
    await scrollTo(tester, find.text('Switch to selling'));
    await tapVisible(tester, find.text('Switch to selling'));
    await waitFor(tester, find.text('Pending approval'));

    if (skipSeed != null) return;
    final api = await adminApi();
    await api.post<void>('admin/shops/${await pendingShopId(api, shop)}/approve');
    await resume(tester);
    await waitFor(tester, find.text('Approved'),
        timeout: const Duration(seconds: 5));
  });

  testWidgets('V13: rejected shop shows the reason', (tester) async {
    // Register is throttled at 5/min; this is the fifth register in the file.
    await pause(tester, const Duration(seconds: 61));
    await launchSignedOut(tester);
    final shop = 'E2E Reject $stamp';
    await registerVendor(tester, shop, 'r');
    final api = await adminApi();
    await api.post<void>(
      'admin/shops/${await pendingShopId(api, shop)}/reject',
      data: {'reason': 'E2E reject reason'},
    );
    await resume(tester);
    await waitFor(tester, find.text('Rejected'),
        timeout: const Duration(seconds: 5));
    expect(find.text('Reason: E2E reject reason'), findsOneWidget);
  }, skip: skipSeed != null);

  testWidgets('V2/V3: rider home; administrator is sent to the website',
      (tester) async {
    await launchSignedOut(tester);
    await signIn(tester, _riderEmail, _seedPassword);
    await waitFor(tester, find.text('Deliveries'));
    await signOutToSignIn(tester);

    await signIn(tester, _adminEmail, _seedPassword);
    await waitFor(tester,
        find.text('Administration is available on the MangiMall website'));
    // The admin session was wiped, so a restart is a guest on Home (002).
    await launch(tester);
    await waitFor(tester, guestHome);
  }, skip: skipSeed != null);

  testWidgets('V18: rapid failed logins show the throttle message',
      (tester) async {
    await launchSignedOut(tester);
    final throttled =
        find.text('Too many attempts, please wait and try again.');
    for (var i = 0; i < 7 && throttled.evaluate().isEmpty; i++) {
      await signIn(tester, 'nobody+$stamp@example.com', 'Wrong-pass-123');
      // Each response replaces the error text; give it time to arrive.
      await pause(tester, const Duration(milliseconds: 1500));
    }
    expect(throttled, findsOneWidget);
  });
}
