import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../app/router.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/auth_controller.dart';

part 'verify_email_banner.g.dart';

/// Whether the user hid the verify banner. In memory only, so the banner
/// returns on every launch until the email is verified (FR-023).
@Riverpod(keepAlive: true)
class VerifyBannerDismissed extends _$VerifyBannerDismissed {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

/// Whether the verify banner shows: signed in, email not verified, and not
/// hidden for this launch.
bool verifyBannerVisible(WidgetRef ref) {
  final auth = ref.watch(authControllerProvider).value;
  final dismissed = ref.watch(verifyBannerDismissedProvider);
  return !dismissed && auth is AuthAuthenticated && !auth.user.isEmailVerified;
}

/// "Verify your email" reminder shown at the top of every authenticated
/// shell while `!user.isEmailVerified` (T055, contracts/navigation.md).
class VerifyEmailBanner extends ConsumerWidget {
  const VerifyEmailBanner({super.key});

  static const message = 'Please verify your email address.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!verifyBannerVisible(ref)) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: scheme.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(
            children: [
              Icon(Icons.mark_email_unread_outlined,
                  color: scheme.onTertiaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: scheme.onTertiaryContainer),
                ),
              ),
              TextButton(
                onPressed: () => context.push(Routes.verifyEmail),
                child: const Text('Verify'),
              ),
              IconButton(
                tooltip: 'Hide for now',
                icon: const Icon(Icons.close),
                color: scheme.onTertiaryContainer,
                onPressed: () =>
                    ref.read(verifyBannerDismissedProvider.notifier).dismiss(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
