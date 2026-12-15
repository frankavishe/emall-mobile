import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/verify_email_screen.dart';
import 'package:mangimall_mobile/features/profile/data/profile_repository.dart';
import 'package:mangimall_mobile/features/profile/presentation/account_screen.dart';
import 'package:mangimall_mobile/features/profile/presentation/edit_profile_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/auth_fixtures.dart';
import '../helpers/catalog_fakes.dart';

class SignedInController extends AuthController {
  SignedInController(this.user);

  final UserProfile user;

  @override
  Future<AuthState> build() async => AuthState.authenticated(user);

  @override
  Future<void> confirmVerification(String code) async =>
      updateUser(user.copyWith(isEmailVerified: true));
}

class MockProfileRepository extends Mock implements ProfileRepository {}

/// Regression: screens pushed over a shell must still return after a save
/// that updates the signed-in user. The real router refreshes on every auth
/// change, which the per-screen tests (with a plain GoRouter) don't do.
void main() {
  late MockProfileRepository profile;
  late ProviderContainer container;

  Future<void> boot(WidgetTester tester) async {
    profile = MockProfileRepository();
    container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(
        () => SignedInController(
          userWith([UserRole.customer], name: 'Ama Mensah'),
        ),
      ),
      profileRepositoryProvider.overrideWithValue(profile),
      ...catalogOverrides(),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: ThemeData(extensions: const [StatusColors.brand]),
        routerConfig: container.read(routerProvider),
      ),
    ));
    await tester.pumpAndSettle();
    container.read(routerProvider).go(Routes.shopAccount);
    await tester.pumpAndSettle();
    expect(find.byType(AccountScreen), findsOneWidget);
  }

  testWidgets('Edit profile returns to Account after saving', (tester) async {
    await boot(tester);
    when(() => profile.updateProfile(
          name: any(named: 'name'),
          phone: any(named: 'phone'),
        )).thenAnswer((inv) async {
      final user = userWith(
        [UserRole.customer],
        name: inv.namedArguments[#name] as String,
      );
      container.read(authControllerProvider.notifier).updateUser(user);
      return user;
    });

    await tester.scrollUntilVisible(find.text('Edit profile'), 200);
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Ama Two',
    );
    final r = container.read(routerProvider);
    // ignore: avoid_print
    print('BEFORE canPop=${r.canPop()} matches=${r.routerDelegate.currentConfiguration.matches.map((m) => m.matchedLocation).toList()} uri=${r.routerDelegate.currentConfiguration.uri}');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    // ignore: avoid_print
    print('AFTER canPop=${r.canPop()} matches=${r.routerDelegate.currentConfiguration.matches.map((m) => m.matchedLocation).toList()} uri=${r.routerDelegate.currentConfiguration.uri}');

    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.text('Ama Two'), findsOneWidget);
  });

  testWidgets('Verify email returns to Account after verifying',
      (tester) async {
    await boot(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Verify').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code'),
      '123456',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
    await tester.pumpAndSettle();

    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
  });
}
