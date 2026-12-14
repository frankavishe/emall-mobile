import 'package:flutter/material.dart';

import '../../domain/product_summary.dart';

/// The text of a stock badge, or null when there is none.
String? stockBadgeText(StockBadge badge) => switch (badge) {
      NoStockBadge() => null,
      OutOfStockBadge() => 'Out of stock',
      LowStockBadge(:final left) => 'Only $left left',
    };

/// "Out of stock" or "Only n left" on a product card; nothing otherwise.
class StockBadgeChip extends StatelessWidget {
  const StockBadgeChip({super.key, required this.badge});

  final StockBadge badge;

  @override
  Widget build(BuildContext context) {
    final text = stockBadgeText(badge);
    if (text == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final out = badge is OutOfStockBadge;
    final bg = out ? scheme.inverseSurface : scheme.errorContainer;
    final fg = out ? scheme.onInverseSurface : scheme.onErrorContainer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}
