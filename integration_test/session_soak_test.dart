// T078 SC-003 / V5: a long session against a backend whose access token
// lives 1 minute must never bounce the user to Sign in.
//
// Run only on purpose (it takes SOAK_MINUTES, default 60). Start a second
// backend with a 1-minute access token, e.g. on port 8001:
//
//   ACCESS_TOKEN_LIFETIME_MINUTES=1 python manage.py runserver 0.0.0.0:8001
//
//   flutter test integration_test/session_soak_test.dart --dart-define=ENV=dev \
//     --dart-define=API_BASE_URL=http://10.0.2.2:8001/api/ \
//     --dart-define=SOAK_MINUTES=60
//
// Every 2 minutes the test simulates an app resume, which re-fetches the
// signed-in user with an expired access token and so forces a silent refresh.
// Count the `/auth/refresh` lines in that backend's log afterwards.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

const _minutes = int.fromEnvironment('SOAK_MINUTES', defaultValue: 60);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> resume(WidgetTester tester) async {
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  testWidgets('no unexpected sign-out over a $_minutes-minute session',
      (tester) async {
    final email =
        'e2e+soak${DateTime.now().millisecondsSinceEpoch}@example.com';
    await launchSignedOut(tester);
    await tester.tap(find.text('Create account'));
    await waitFor(tester, find.text('Shop on MangiMall'));
    await tester.tap(find.text('Shop on MangiMall'));
    await waitFor(tester, field('Name'));
    await tester.enterText(field('Name'), 'E2E Soak');
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), 'E2e-pass-12345');
    await tapVisible(
        tester, find.widgetWithText(FilledButton, 'Create account'));
    await waitFor(tester, find.text('Home'));

    final end = DateTime.now().add(const Duration(minutes: _minutes));
    var checks = 0;
    while (DateTime.now().isBefore(end)) {
      // V5: 70 s after sign-in the access token has expired.
      await pause(
          tester, Duration(seconds: checks == 0 ? 70 : 120));
      await resume(tester);
      await pause(tester, const Duration(seconds: 5));
      checks++;
      expect(signInButton, findsNothing,
          reason: 'signed out after $checks checks');
      // Page title plus the bottom-nav label.
      expect(find.text('Home'), findsWidgets);
      debugPrint('SOAK check $checks ok');
    }
  }, timeout: const Timeout(Duration(minutes: _minutes + 10)));
}
