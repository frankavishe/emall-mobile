// T076: end-to-end auth flow against the local dev backend.
//
// Prerequisites: the emall backend on `feature/mobile-token-auth`, running
// `python manage.py runserver 0.0.0.0:8000`, and an Android emulator
// (the dev base URL is http://10.0.2.2:8000/api/).
//
//   flutter test integration_test/auth_flow_test.dart --dart-define=ENV=dev
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mangimall_mobile/app/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const password = 'E2e-pass-12345';
  final email = 'e2e+${DateTime.now().millisecondsSinceEpoch}@example.com';

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  /// Pumps until [finder] appears; network calls make pumpAndSettle unsafe.
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $finder');
  }

  /// A fresh ProviderScope simulates a cold start; secure storage persists.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const App()));
  }

  Finder customerHome() => find.text('Home');

  testWidgets('register, sign out, sign in, restart stays signed in',
      (tester) async {
    await launch(tester);

    // Start signed out: if a previous run left a session, sign out first.
    await waitFor(
      tester,
      find.byWidgetPredicate((w) =>
          w is Text && (w.data == 'Create account' || w.data == 'Home')),
    );
    if (customerHome().evaluate().isNotEmpty) {
      await _signOut(tester, waitFor);
    }

    // Register a customer.
    await tester.tap(find.text('Create account'));
    await waitFor(tester, find.text('Shop on MangiMall'));
    await tester.tap(find.text('Shop on MangiMall'));
    await waitFor(tester, field('Name'));
    await tester.enterText(field('Name'), 'E2E Customer');
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), password);
    final create = find.widgetWithText(FilledButton, 'Create account');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await waitFor(tester, customerHome());

    // Sign out, then sign in again.
    await _signOut(tester, waitFor);
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await waitFor(tester, customerHome());

    // Restart: the stored refresh token restores the session.
    await launch(tester);
    await waitFor(tester, customerHome());
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsNothing);
  });
}

Future<void> _signOut(
  WidgetTester tester,
  Future<void> Function(WidgetTester, Finder, {Duration timeout}) waitFor,
) async {
  await tester.tap(find.text('Account').last);
  await waitFor(tester, find.text('Sign out'));
  final button = find.text('Sign out').first;
  await tester.ensureVisible(button);
  await tester.tap(button);
  // Confirm dialog.
  await waitFor(tester, find.text('Sign out?'));
  await tester.tap(find.text('Sign out').last);
  await waitFor(tester, find.widgetWithText(FilledButton, 'Sign in'));
}
