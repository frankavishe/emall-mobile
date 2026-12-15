import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/network/api_exception.dart';
import '../domain/catalog_failures.dart';
import '../domain/product_detail.dart';
import '../domain/review.dart';
import '../domain/shop.dart';
import 'product_providers.dart';
import 'widgets/catalog_image.dart';
import 'widgets/product_grid.dart' show GridMessage;
import 'widgets/product_page_skeleton.dart';
import 'widgets/rating_stars.dart';
import 'widgets/related_row.dart';
import 'widgets/root_back.dart';

/// The product page (US2): carousel, price, stock, category, description,
/// shop, rating and reviews, related products and Add to cart (FR-006 to
/// FR-011). A null [id] (a non-numeric link) is shown as not found without
/// a request.
class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.id});

  final int? id;

  static const notFoundText = 'This product is no longer available';
  static const comingSoonText = 'Cart is coming soon';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final Widget body;
    Widget? bottom;
    if (id == null) {
      body = const _NotFound();
    } else {
      final async = ref.watch(productDetailProvider(id));
      final product = async.value;
      if (product != null) {
        body = _Details(product: product);
        bottom = _AddToCartBar(inStock: product.inStock);
      } else if (async.error is CatalogNotFound) {
        body = const _NotFound();
      } else if (async.hasError) {
        body = GridMessage(
          icon: Icons.error_outline,
          text: ApiException.from(async.error!).message,
          onRetry: () => ref.invalidate(productDetailProvider(id)),
        );
      } else {
        body = const ProductPageSkeleton();
      }
    }
    // Its own messenger, so a SnackBar shown here stays with this page
    // instead of following the user onto the image viewer.
    return RootBackScope(
      child: ScaffoldMessenger(
        child: Scaffold(
          appBar: AppBar(leading: const RootBackButton()),
          body: body,
          bottomNavigationBar: bottom,
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              ProductScreen.notFoundText,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(Routes.shopHome),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = product;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Carousel(
          images: p.images,
          onOpen: (i) => context.push(Routes.productImagesPath(p.id, index: i)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                formatTzs(p.priceTzs),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    p.inStock ? 'In stock' : 'Out of stock',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: p.inStock
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                  ),
                  if (p.category != null) Text(p.category!.name, style: muted),
                ],
              ),
              if (p.description.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(p.description, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        _ShopTile(shop: p.shop),
        const Divider(height: 1),
        _Reviews(
          average: p.averageRating,
          count: p.reviewCount,
          reviews: p.reviews,
        ),
        RelatedRow(productId: p.id),
      ],
    );
  }
}

/// Swipeable product images with an "i / N" indicator; a tap opens the
/// full-screen viewer. No images shows the brand placeholder.
class _Carousel extends StatefulWidget {
  const _Carousel({required this.images, required this.onOpen});

  final List<ProductImage> images;
  final ValueChanged<int> onOpen;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    // Square, but never taller than half the screen (tablets, landscape).
    final maxHeight = MediaQuery.sizeOf(context).height * 0.5;
    if (images.isEmpty) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: const AspectRatio(
          aspectRatio: 1,
          child: CatalogImagePlaceholder(),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => Semantics(
                label: 'Image ${i + 1} of ${images.length}',
                hint: 'Opens full screen',
                button: true,
                image: true,
                child: GestureDetector(
                  onTap: () => widget.onOpen(i),
                  child: CatalogImage(url: images[i].url),
                ),
              ),
            ),
            if (images.length > 1)
              Positioned(
                right: 12,
                bottom: 12,
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        '${_index + 1} / ${images.length}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: scheme.onInverseSurface),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({required this.shop});

  final ShopRef shop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final logo = shop.logoUrl;
    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        child: logo == null || logo.isEmpty
            ? Text(shop.initials)
            : ClipOval(
                child: SizedBox.square(
                  dimension: 40,
                  child: CatalogImage(url: logo),
                ),
              ),
      ),
      title: Text(shop.name),
      subtitle: const Text('Visit shop'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.shopPath(shop.id)),
    );
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews({
    required this.average,
    required this.count,
    required this.reviews,
  });

  final double? average;
  final int count;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final average = this.average;
    final hasReviews = count > 0 && average != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reviews', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (!hasReviews)
            Text(
              'No reviews yet',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Semantics(
              label:
                  'Rated ${average.toStringAsFixed(1)} out of 5, '
                  '$count ${count == 1 ? 'review' : 'reviews'}',
              excludeSemantics: true,
              child: Row(
                children: [
                  RatingStars(rating: average, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '($count ${count == 1 ? 'review' : 'reviews'})',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            for (final r in reviews) _ReviewTile(review: r),
          ],
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.authorName,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Text(formatEat(review.createdAt), style: muted),
              ],
            ),
            const SizedBox(height: 4),
            ReviewStars(rating: review.rating),
            if (review.comment != null) ...[
              const SizedBox(height: 4),
              Text(review.comment!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

/// Five stars, [rating] of them filled. Read as "Rated n out of 5".
class ReviewStars extends StatelessWidget {
  const ReviewStars({super.key, required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    final empty = Theme.of(context).colorScheme.outlineVariant;
    return Semantics(
      label: 'Rated $rating out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 16,
              color: i <= rating ? const Color(0xFFF59E0B) : empty,
            ),
        ],
      ),
    );
  }
}

/// The bottom "Add to cart" button. Cart arrives in phase 003, so it only
/// says so for now; disabled when out of stock (FR-010).
class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.inStock});

  final bool inStock;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(
        height: 52,
        child: FilledButton.icon(
          icon: const Icon(Icons.add_shopping_cart),
          label: Text(inStock ? 'Add to cart' : 'Out of stock'),
          onPressed: inStock
              ? () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text(ProductScreen.comingSoonText)),
                  )
              : null,
        ),
      ),
    );
  }
}
