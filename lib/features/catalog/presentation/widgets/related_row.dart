import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../product_providers.dart';
import 'product_card.dart';

/// "Related products": a horizontal row of cards under a product (FR-009).
/// Hidden while loading, on failure and when there are none, because it is
/// extra to the page.
class RelatedRow extends ConsumerWidget {
  const RelatedRow({super.key, required this.productId});

  final int productId;

  static const cardWidth = 160.0;
  static const title = 'Related products';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(relatedProductsProvider(productId)).value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    final height = cardWidth +
        MediaQuery.textScalerOf(context).scale(ProductCard.textBlockHeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: cardWidth,
              child: ProductCard(
                key: ValueKey(items[i].id),
                product: items[i],
                onTap: () => context.push(Routes.productPath(items[i].id)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
