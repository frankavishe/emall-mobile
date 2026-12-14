import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/format/money.dart';
import '../../domain/product_summary.dart';
import 'catalog_image.dart';
import 'rating_stars.dart';
import 'stock_badge.dart';

/// A product in a grid or row (FR-004): image, stock badge, name (2 lines),
/// price in TZS, shop and, when reviewed, the rating. Read by screen
/// readers as one button.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final ProductSummary product;
  final VoidCallback onTap;

  /// Height of the text block under the square image, before text scaling.
  static const textBlockHeight = 104.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = product;
    final price = formatTzs(p.priceTzs);
    final badge = stockBadgeText(p.stockBadge);
    final label = [p.name, price, p.shopName, ?badge].join(', ');
    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CatalogImage(url: p.thumbnailUrl),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: StockBadgeChip(badge: p.stockBadge),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        price,
                        maxLines: 1,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.shopName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (p.reviewCount > 0 && p.averageRating != null)
                            RatingStars(
                              rating: p.averageRating!,
                              count: p.reviewCount,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
