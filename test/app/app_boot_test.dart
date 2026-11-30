import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/app.dart';
import 'package:mangimall_mobile/core/connectivity/connectivity_provider.dart';

void main() {
  testWidgets('boots to the sign-in placeholder', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        connectivityChangesProvider.overrideWith(
          (ref) => Stream.value([ConnectivityResult.wifi]),
        ),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);
    expect(find.textContaining("You're offline"), findsNothing);
  });

  testWidgets('shows the offline banner when connectivity is lost',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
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
