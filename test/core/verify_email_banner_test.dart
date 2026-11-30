import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/router.dart';
import 'package:mangimall_mobile/core/widgets/verify_email_banner.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';

import '../helpers/auth_fixtures.dart';

class FixedAuthController extends AuthController {
  FixedAuthController(this.initial);

  final AuthState initial;

  @override
  Future<AuthState> build() async => initial;
}

void main() {
  Future<void> pump(WidgetTester tester, {required bool verified}) async {
    final user =
        userWith([UserRole.customer]).copyWith(isEmailVerified: verified);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: VerifyEmailBanner()),
        ),
        GoRoute(
          path: Routes.verifyEmail,
          builder: (_, _) => const Text('VERIFY PAGE'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => FixedAuthController(AuthState.authenticated(user)),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shown for an unverified user and links to /verify-email',
      (tester) async {
    await pump(tester, verified: false);
    expect(find.text(VerifyEmailBanner.message), findsOneWidget);
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('VERIFY PAGE'), findsOneWidget);
  });

  testWidgets('hidden for a verified user', (tester) async {
    await pump(tester, verified: true);
    expect(find.text(VerifyEmailBanner.message), findsNothing);
  });

  testWidgets('can be hidden for the session', (tester) async {
    await pump(tester, verified: false);
    await tester.tap(find.byTooltip('Hide for now'));
    await tester.pumpAndSettle();
    expect(find.text(VerifyEmailBanner.message), findsNothing);
  });
}
