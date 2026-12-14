// T076: end-to-end auth flow against the local dev backend.
//
// Prerequisites: the emall backend on `feature/mobile-token-auth`, running
// `python manage.py runserver 0.0.0.0:8000`, and an Android emulator
// (the dev base URL is http://10.0.2.2:8000/api/).
//
//   flutter test integration_test/auth_flow_test.dart --dart-define=ENV=dev
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const password = 'E2e-pass-12345';
  final email = 'e2e+${DateTime.now().millisecondsSinceEpoch}@example.com';

  Finder customerHome() => find.text('Home');

  testWidgets('register, sign out, sign in, restart stays signed in',
      (tester) async {
    // Start signed out: if a previous run left a session, sign out first.
    await launchSignedOut(tester);

    // Register a customer.
    await tester.tap(find.text('Create account'));
    await waitFor(tester, find.text('Shop on MangiMall'));
    await tester.tap(find.text('Shop on MangiMall'));
    await waitFor(tester, field('Name'));
    await tester.enterText(field('Name'), 'E2E Customer');
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), password);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Create account'));
    await waitFor(tester, customerHome());

    // Sign out, then sign in again.
    await signOutToSignIn(tester);
    await signIn(tester, email, password);
    await waitFor(tester, customerHome());

    // Restart: the stored refresh token restores the session.
    await launch(tester);
    await waitFor(tester, customerHome());
    // A guest also lands on Home (002); the Account tab tells them apart.
    await tester.tap(find.text('Account').last);
    await scrollTo(tester, find.text('Sign out'));
    expect(guestAccountPrompt, findsNothing);
  });
}
