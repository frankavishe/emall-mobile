import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/shop_summary.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/profile/data/profile_repository.dart';
import 'package:mangimall_mobile/features/profile/presentation/account_screen.dart';
import 'package:mangimall_mobile/features/profile/presentation/edit_profile_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/auth_fixtures.dart';

class SignedInController extends AuthController {
  SignedInController(this.user);

  final UserProfile user;

  @override
  Future<AuthState> build() async => AuthState.authenticated(user);
}

class MockProfileRepository extends Mock implements ProfileRepository {}

/// T070 / quickstart V16.
void main() {
  late MockProfileRepository profile;
  late ProviderContainer container;

  setUp(() => profile = MockProfileRepository());

  Future<void> pump(WidgetTester tester, UserProfile user) async {
    final router = GoRouter(
      initialLocation: Routes.shopAccount,
      routes: [
        GoRoute(
          path: Routes.shopAccount,
          builder: (_, _) => const AccountScreen(),
        ),
        GoRoute(
          path: Routes.accountEdit,
          builder: (_, _) => const EditProfileScreen(),
        ),
        GoRoute(
          path: Routes.verifyEmail,
          builder: (_, _) => const Text('VERIFY PAGE'),
        ),
      ],
    );
    addTearDown(router.dispose);
    container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(() => SignedInController(user)),
      profileRepositoryProvider.overrideWithValue(profile),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: ThemeData(extensions: const [StatusColors.brand]),
        routerConfig: router,
      ),
    ));
    await tester.pumpAndSettle();
  }

  group('account screen', () {
    testWidgets('shows name, email, role, verification and initials',
        (tester) async {
      await pump(tester, userWith([UserRole.customer], name: 'Ama Mensah'));
      expect(find.text('Ama Mensah'), findsOneWidget);
      expect(find.text('ama@example.com'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Not verified'), findsOneWidget);
      expect(find.byKey(const Key('avatarInitials')), findsOneWidget);
      expect(find.text('AM'), findsOneWidget);
      // Customers get no shops and no mode switch.
      expect(find.text('Your shop'), findsNothing);
      expect(find.text('Switch to shopping'), findsNothing);
    });

    testWidgets('Verify opens the verification screen', (tester) async {
      await pump(tester, userWith([UserRole.customer]));
      await tester.tap(find.widgetWithText(TextButton, 'Verify'));
      await tester.pumpAndSettle();
      expect(find.text('VERIFY PAGE'), findsOneWidget);
    });

    testWidgets('a verified user sees Verified and no Verify action',
        (tester) async {
      await pump(
        tester,
        userWith([UserRole.customer]).copyWith(isEmailVerified: true),
      );
      expect(find.text('Verified'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Verify'), findsNothing);
    });

    testWidgets('vendors see their shops with statuses and the mode switch',
        (tester) async {
      await pump(
        tester,
        userWith([UserRole.customer, UserRole.vendor]).copyWith(shops: const [
          ShopSummary(id: 1, name: 'Ama Goods', status: ShopStatus.pending),
          ShopSummary(id: 2, name: 'Ama Fixes', status: ShopStatus.approved),
        ]),
      );
      expect(find.text('Customer, Vendor'), findsOneWidget);
      expect(find.text('Your shops'), findsOneWidget);
      expect(find.text('Ama Goods'), findsOneWidget);
      expect(find.text('Pending approval'), findsOneWidget);
      expect(find.text('Ama Fixes'), findsOneWidget);
      expect(find.text('Approved'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Switch to shopping'), 200);
      expect(find.text('Switch to shopping'), findsOneWidget);
    });
  });

  group('edit profile', () {
    Future<void> openEdit(WidgetTester tester) async {
      await pump(tester, userWith([UserRole.customer], name: 'Ama Mensah'));
      await tester.scrollUntilVisible(find.text('Edit profile'), 200);
      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    testWidgets('is prefilled and rejects an empty name', (tester) async {
      await openEdit(tester);
      expect(
        tester.widget<TextFormField>(field('Name')).controller!.text,
        'Ama Mensah',
      );
      await tester.enterText(field('Name'), '   ');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your name.'), findsOneWidget);
      verifyNever(() => profile.updateProfile(
            name: any(named: 'name'),
            phone: any(named: 'phone'),
          ));
    });

    testWidgets('saving a valid name updates the user and returns',
        (tester) async {
      when(() => profile.updateProfile(
            name: any(named: 'name'),
            phone: any(named: 'phone'),
          )).thenAnswer((inv) async {
        final updated = userWith(
          [UserRole.customer],
          name: (inv.namedArguments[#name] as String).trim(),
        );
        container
            .read(authControllerProvider.notifier)
            .updateUser(updated);
        return updated;
      });
      await openEdit(tester);
      await tester.enterText(field('Name'), 'Ama B. Mensah');
      await tester.enterText(field('Phone (optional)'), '+255712345678');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      verify(() => profile.updateProfile(
            name: 'Ama B. Mensah',
            phone: '+255712345678',
          )).called(1);
      expect(find.text(EditProfileScreen.savedMessage), findsOneWidget);
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(find.text('Ama B. Mensah'), findsOneWidget);
    });

    testWidgets('server field errors show under the fields', (tester) async {
      when(() => profile.updateProfile(
            name: any(named: 'name'),
            phone: any(named: 'phone'),
          )).thenThrow(const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 400,
        message: 'Enter a valid phone number, e.g. +255712345678.',
        fieldErrors: {
          'phone': ['Enter a valid phone number, e.g. +255712345678.'],
        },
      ));
      await openEdit(tester);
      await tester.enterText(field('Phone (optional)'), '12');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid phone number, e.g. +255712345678.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('editProfileError')), findsNothing);
    });
  });
}
