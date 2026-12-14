import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/domain/shop_summary.dart';
import '../../auth/domain/user_profile.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/mode_switch_tile.dart';
import '../../vendor_status/presentation/vendor_home_screen.dart';
import 'user_avatar.dart';

/// "Customer", "Customer, Vendor", "Rider"... from the user's roles.
String roleLabel(UserProfile user) {
  const names = {
    UserRole.customer: 'Customer',
    UserRole.vendor: 'Vendor',
    UserRole.rider: 'Rider',
  };
  final labels = [
    for (final r in user.effectiveRoles) ?names[r],
  ];
  return labels.isEmpty ? 'Member' : labels.join(', ');
}

/// The Account tab in every shell (US7, T072, FR-032): profile details,
/// vendor shops, the Seller/Shop switch, Edit profile and Sign out.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: user == null
          ? const SizedBox.shrink()
          : RefreshIndicator(
              onRefresh: () async {
                try {
                  await ref.read(authControllerProvider.notifier).refreshUser();
                } on ApiException catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.message)),
                    );
                  }
                }
              },
              child: _AccountBody(user: user),
            ),
    );
  }
}

class _AccountBody extends ConsumerWidget {
  const _AccountBody({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Semantics(
            button: true,
            label: 'Edit profile',
            excludeSemantics: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.push(Routes.accountEdit),
              child: UserAvatar(user: user, radius: 44),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        Text(
          user.email,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Role'),
                trailing: Text(roleLabel(user)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  user.isEmailVerified
                      ? Icons.verified_outlined
                      : Icons.mark_email_unread_outlined,
                ),
                title: const Text('Email'),
                subtitle: Text(
                  user.isEmailVerified ? 'Verified' : 'Not verified',
                ),
                trailing: user.isEmailVerified
                    ? null
                    : TextButton(
                        onPressed: () => context.push(Routes.verifyEmail),
                        child: const Text('Verify'),
                      ),
              ),
              if (user.phone case final phone? when phone.isNotEmpty) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  trailing: Text(phone),
                ),
              ],
            ],
          ),
        ),
        if (user.isVendor) ...[
          const SizedBox(height: 24),
          Text(
            user.shops.length == 1 ? 'Your shop' : 'Your shops',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (user.shops.isEmpty)
            Text(
              'No shops yet.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, shop) in user.shops.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _ShopRow(shop: shop),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
          const ModeSwitchTile(),
        ],
        const SizedBox(height: 24),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.accountEdit),
          ),
        ),
        const SizedBox(height: 24),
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
              // A guest stays on the public Account tab, so land on Home
              // explicitly (002 navigation, phase-001 V8).
              if (context.mounted) context.go(Routes.shopHome);
            }
          },
        ),
      ],
    );
  }
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.shop});

  final ShopSummary shop;

  @override
  Widget build(BuildContext context) {
    final reason = shop.statusReason?.trim();
    return ListTile(
      leading: const Icon(Icons.storefront_outlined),
      title: Text(shop.name),
      subtitle: shop.status == ShopStatus.rejected &&
              reason != null &&
              reason.isNotEmpty
          ? Text('Reason: $reason')
          : null,
      trailing: ShopStatusChip(status: shop.status),
    );
  }
}
