// Shared helpers for the on-device integration tests. They need the local dev
// backend; see quickstart.md section 1.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/app.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

final Finder signInButton = find.widgetWithText(FilledButton, 'Sign in');

/// Only the Sign in screen has this link (the guest prompt also has a
/// "Sign in" button).
final Finder signInScreen = find.text('Forgot password?');

/// The guest Account tab's prompt (002).
final Finder guestAccountPrompt = find.text('Sign in or create an account');

/// The guest Home tab (002): a guest lands here after launch and sign-out.
/// The title is "Home" while the tab is a placeholder; later phases keep the
/// "Home" navigation label.
final Finder guestHome = find.widgetWithText(AppBar, 'Home');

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

/// Keeps pumping frames for [duration] of real time (backend throttles are
/// counted in real minutes).
Future<void> pause(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

/// A fresh ProviderScope simulates a cold start; secure storage persists.
Future<void> launch(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const App()));
}

/// Launches and makes sure the app ends on the Sign in screen, signing out a
/// session left over from a previous run. Since 002 a guest lands on Home,
/// so Sign in is opened through the Account tab's prompt.
Future<void> launchSignedOut(WidgetTester tester) async {
  await launch(tester);
  final account = find.text('Account');
  final admin = find.text('Back to sign in');
  await waitForAny(tester, [account, signInScreen, admin]);
  // A session-ended restore shows Sign in directly.
  if (signInScreen.evaluate().isNotEmpty) return;
  if (admin.evaluate().isNotEmpty) {
    await tester.tap(admin);
    await waitFor(tester, account);
  }
  await tester.tap(account.last);
  await waitForAny(tester, [guestAccountPrompt, find.text('Sign out')]);
  if (guestAccountPrompt.evaluate().isEmpty) await signOut(tester);
  await openSignInFromAccount(tester);
}

/// As a guest, opens Sign in from the Account tab's prompt.
Future<void> openSignInFromAccount(WidgetTester tester) async {
  await tester.tap(find.text('Account').last);
  await waitFor(tester, guestAccountPrompt);
  await tester.tap(signInButton);
  await waitFor(tester, signInScreen);
}

/// Waits for [finder], scrolling the visible list down when it is built
/// lazily below the fold.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 300));
    if (finder.evaluate().isNotEmpty) return;
    final lists = find.byType(Scrollable);
    if (lists.evaluate().isNotEmpty) {
      await tester.drag(lists.first, const Offset(0, -300));
    }
  }
  await waitFor(tester, finder, timeout: const Duration(seconds: 5));
}

/// Pumps until any of [finders] appears.
Future<void> waitForAny(
  WidgetTester tester,
  List<Finder> finders, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finders.any((f) => f.evaluate().isNotEmpty)) return;
  }
  throw TestFailure('Timed out waiting for any of $finders');
}

Future<void> signIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(field('Email'), email);
  await tester.enterText(field('Password'), password);
  await tester.tap(signInButton);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Signs out from the Account tab (present in all three shells). Since 002
/// the user lands on the guest Home.
Future<void> signOut(WidgetTester tester) async {
  await tester.tap(find.text('Account').last);
  await scrollTo(tester, find.text('Sign out'));
  await tapVisible(tester, find.text('Sign out').first);
  await waitFor(tester, find.text('Sign out?'));
  await tester.tap(find.text('Sign out').last);
  await waitFor(tester, guestHome);
}

/// Signs out, then opens Sign in from the guest Account tab.
Future<void> signOutToSignIn(WidgetTester tester) async {
  await signOut(tester);
  await openSignInFromAccount(tester);
}
