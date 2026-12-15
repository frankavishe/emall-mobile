import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/shells/shell_scaffold.dart';
import 'package:mangimall_mobile/core/widgets/verify_email_banner.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';

import '../helpers/auth_fixtures.dart';

class _FixedAuth extends AuthController {
  _FixedAuth(this.initial);
  final AuthState initial;

  @override
  Future<AuthState> build() async => initial;
}

/// The status-bar inset must be applied once: a hidden banner used to keep
/// an empty SafeArea, so the tab's own app bar added the inset again.
void main() {
  const statusBar = 40.0;
  late double bodyTopPadding;

  Future<void> pump(WidgetTester tester, AuthState auth) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authControllerProvider.overrideWith(() => _FixedAuth(auth))],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 800),
              padding: EdgeInsets.only(top: statusBar),
              viewPadding: EdgeInsets.only(top: statusBar),
            ),
            child: ShellScaffold(
              navigationBar: const SizedBox(height: 56),
              body: Builder(
                builder: (context) {
                  bodyTopPadding = MediaQuery.paddingOf(context).top;
                  return const SizedBox.expand(key: Key('tab-body'));
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no banner: the tab starts at the top and keeps the inset',
      (tester) async {
    await pump(tester, const AuthState.unauthenticated());
    expect(find.byType(VerifyEmailBanner), findsNothing);
    expect(tester.getTopLeft(find.byKey(const Key('tab-body'))).dy, 0);
    expect(bodyTopPadding, statusBar);
  });

  testWidgets('verified user: same as no banner', (tester) async {
    final user =
        userWith([UserRole.customer]).copyWith(isEmailVerified: true);
    await pump(tester, AuthState.authenticated(user));
    expect(tester.getTopLeft(find.byKey(const Key('tab-body'))).dy, 0);
    expect(bodyTopPadding, statusBar);
  });

  testWidgets('banner shown: it takes the inset and the tab gets none',
      (tester) async {
    final user =
        userWith([UserRole.customer]).copyWith(isEmailVerified: false);
    await pump(tester, AuthState.authenticated(user));
    expect(find.text(VerifyEmailBanner.message), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(VerifyEmailBanner.message)).dy,
      greaterThanOrEqualTo(statusBar),
    );
    expect(bodyTopPadding, 0);
  });
}
