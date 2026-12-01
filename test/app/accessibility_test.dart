import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/admin_blocked_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/auth/presentation/forgot_password_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/register_choice_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/register_customer_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/register_vendor_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/reset_password_screen.dart';
import 'package:mangimall_mobile/features/auth/presentation/sign_in_screen.dart';
import 'package:mangimall_mobile/features/profile/presentation/account_screen.dart';
import 'package:mangimall_mobile/features/profile/presentation/edit_profile_screen.dart';

import '../helpers/auth_fixtures.dart';

class _FixedController extends AuthController {
  _FixedController(this.initial);

  final AuthState initial;

  @override
  Future<AuthState> build() async => initial;
}

/// T074: tap targets >= 48dp, labelled tap targets, text contrast in both
/// themes, and no overflow at a 1.3 text scale on a small phone.
void main() {
  final UserProfile customer =
      userWith([UserRole.customer], name: 'Ama Mensah');

  final screens = <String, (Widget, AuthState)>{
    'sign in': (const SignInScreen(), const AuthState.unauthenticated()),
    'register choice':
        (const RegisterChoiceScreen(), const AuthState.unauthenticated()),
    'register customer':
        (const RegisterCustomerScreen(), const AuthState.unauthenticated()),
    'register vendor':
        (const RegisterVendorScreen(), const AuthState.unauthenticated()),
    'forgot password':
        (const ForgotPasswordScreen(), const AuthState.unauthenticated()),
    'reset password':
        (const ResetPasswordScreen(), const AuthState.unauthenticated()),
    'admin blocked': (const AdminBlockedScreen(), const AuthState.adminBlocked()),
    'account': (const AccountScreen(), AuthState.authenticated(customer)),
    'edit profile':
        (const EditProfileScreen(), AuthState.authenticated(customer)),
  };

  for (final (themeName, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    for (final MapEntry(key: name, value: (screen, auth)) in screens.entries) {
      testWidgets('$name ($themeName) meets a11y guidelines', (tester) async {
        final handle = tester.ensureSemantics();
        tester.view
          ..physicalSize = const Size(360, 740) * 3
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        final router = GoRouter(
          routes: [GoRoute(path: '/', builder: (_, _) => screen)],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixedController(auth)),
          ],
          child: MaterialApp.router(
            theme: theme,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
          ),
        ));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
