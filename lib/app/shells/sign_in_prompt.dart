import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/primary_button.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../router.dart';

/// What a guest sees on the Cart, Orders and Account tabs
/// (002 contracts/navigation.md "Guest sign-in prompt"). "Sign in" returns
/// to [fromPath] afterwards; "Create account" lands on Home.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.fromPath,
  });

  final IconData icon;
  final String title;
  final String message;
  final String fromPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(icon, size: 48, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Sign in',
                  // `go`, not `push`: go_router redirects only on the base
                  // location, so a Sign in pushed above this (guest-allowed)
                  // tab would stay on screen after signing in. `fromPath`
                  // is a fixed route path; `/` is legal in a query.
                  onPressed: () async =>
                      context.go('${Routes.signIn}?from=$fromPath'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.go(Routes.register),
                  child: const Text('Create account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Builds [signedIn] for a signed-in user and [guest] otherwise.
class GuestAware extends ConsumerWidget {
  const GuestAware({super.key, required this.signedIn, required this.guest});

  final WidgetBuilder signedIn;
  final WidgetBuilder guest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    return auth is AuthAuthenticated ? signedIn(context) : guest(context);
  }
}
