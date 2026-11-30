import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../auth/domain/shop_summary.dart';
import '../../auth/domain/user_role.dart';
import '../data/vendor_shops_repository.dart';

part 'vendor_home_screen.g.dart';

/// The signed-in vendor's shops, refetched on resume and pull-to-refresh
/// (FR-031).
@riverpod
Future<List<ShopSummary>> vendorShops(Ref ref) =>
    ref.watch(vendorShopsRepositoryProvider).fetchShops();

/// Seller home (US4, T061): each shop with its approval status, plus the
/// seller tools, which stay locked until a shop is approved (FR-029/030).
/// The tools themselves arrive in Phase 006.
class VendorHomeScreen extends ConsumerStatefulWidget {
  const VendorHomeScreen({super.key});

  static const lockedMessage = 'Your shop is awaiting approval by MangiMall.';

  @override
  ConsumerState<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends ConsumerState<VendorHomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(vendorShopsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() => ref.refresh(vendorShopsProvider.future);

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(vendorShopsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My shop')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: AsyncView<List<ShopSummary>>(
          value: shops,
          onRetry: () => ref.invalidate(vendorShopsProvider),
          isEmpty: (list) => list.isEmpty,
          empty: const _Scrollable(
            child: _EmptyShops(),
          ),
          data: (list) => _ShopsView(shops: list),
        ),
      ),
    );
  }
}

/// Keeps pull-to-refresh working when the content is not a list.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _EmptyShops extends StatelessWidget {
  const _EmptyShops();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.storefront_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'No shops found for this account. '
            'If this looks wrong, contact MangiMall support.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ShopsView extends StatelessWidget {
  const _ShopsView({required this.shops});

  final List<ShopSummary> shops;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = shops.any((s) => s.status == ShopStatus.approved);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          shops.length == 1 ? 'Your shop' : 'Your shops',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final shop in shops) ...[
          _ShopCard(shop: shop),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        Text('Seller tools', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (!unlocked) ...[
          Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  VendorHomeScreen.lockedMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (icon, label) in const [
                (Icons.inventory_2_outlined, 'Products'),
                (Icons.receipt_long_outlined, 'Orders'),
                (Icons.payments_outlined, 'Earnings'),
              ])
                _ToolTile(icon: icon, label: label, unlocked: unlocked),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.unlocked,
  });

  final IconData icon;
  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: unlocked,
      leading: Icon(icon),
      title: Text(label),
      trailing: Icon(
        unlocked ? Icons.chevron_right : Icons.lock_outline,
        semanticLabel: unlocked ? null : 'Locked',
      ),
      onTap: unlocked
          ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$label is coming soon.')),
              )
          : null,
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop});

  final ShopSummary shop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reason = shop.statusReason?.trim();
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(shop.name, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 8),
                ShopStatusChip(status: shop.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              switch (shop.businessType) {
                BusinessType.services => 'Services',
                _ => 'Goods',
              },
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (shop.status == ShopStatus.rejected &&
                reason != null &&
                reason.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Reason: $reason',
                key: const Key('rejectionReason'),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A status pill in the brand status colors.
class ShopStatusChip extends StatelessWidget {
  const ShopStatusChip({super.key, required this.status});

  final ShopStatus status;

  static String labelFor(ShopStatus status) => switch (status) {
        ShopStatus.pending => 'Pending approval',
        ShopStatus.approved => 'Approved',
        ShopStatus.rejected => 'Rejected',
        ShopStatus.unknown => 'Unknown',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>() ?? StatusColors.brand;
    final color = switch (status) {
      ShopStatus.pending => colors.pending,
      ShopStatus.approved => colors.approved,
      ShopStatus.rejected => colors.rejected,
      ShopStatus.unknown => theme.colorScheme.outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Text(
        labelFor(status),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
