import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/confirm_dialog.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/mode_switch_tile.dart';

/// Temporary Account tab for US1: shows who is signed in and a Sign out
/// button (with a confirm dialog), plus the vendor mode switch (US4).
/// Replaced by the full Account screen in
/// US7 (T072).
class TempAccountTab extends ConsumerWidget {
  const TempAccountTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (user != null) ...[
            CircleAvatar(
              radius: 32,
              child: Text(user.initials, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Text(user.email, textAlign: TextAlign.center),
            const SizedBox(height: 32),
            if (user.isVendor) ...[
              const ModeSwitchTile(),
              const SizedBox(height: 16),
            ],
          ],
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: 'Sign out?',
                message: "You'll need to sign in again on this device.",
                confirmLabel: 'Sign out',
                destructive: true,
              );
              if (confirmed) {
                await ref.read(authControllerProvider.notifier).signOut();
              }
            },
          ),
        ],
      ),
    );
  }
}
