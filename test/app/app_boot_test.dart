import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/app.dart';
import 'package:mangimall_mobile/core/connectivity/connectivity_provider.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/catalog/presentation/home_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/auth_fixtures.dart';
import '../helpers/catalog_fakes.dart';

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    // No stored session: the splash restores to the guest Home (002).
    when(() => repo.restoreSession()).thenAnswer((_) async => null);
  });

  testWidgets('boots a guest to Home, with Sign in on the Account tab',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        ...catalogOverrides(),
        connectivityChangesProvider.overrideWith(
          (ref) => Stream.value([ConnectivityResult.wifi]),
        ),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.textContaining("You're offline"), findsNothing);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in or create an account'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets('shows the offline banner when connectivity is lost',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        ...catalogOverrides(),
        connectivityChangesProvider.overrideWith(
          (ref) => Stream.value([ConnectivityResult.none]),
        ),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsOneWidget);
  });
}
