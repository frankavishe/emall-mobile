import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/paged.dart';
import '../../domain/product_query.dart';
import '../../domain/product_summary.dart';
import '../paged_products_notifier.dart';
import 'product_card.dart';
import 'product_card_skeleton.dart';

/// An infinitely scrolling product grid for [query] (FR-003, FR-005,
/// FR-020): skeletons while the first page loads, pull to refresh, the next
/// page within 600 px of the end, and empty, error and end-of-list states.
/// Optional [topSlivers] (e.g. a `SliverAppBar`) and [header] box content
/// scroll above the grid.
class ProductGrid extends ConsumerStatefulWidget {
  const ProductGrid({
    super.key,
    required this.query,
    this.header,
    this.empty,
    this.topSlivers = const [],
  });

  final ProductQuery query;
  final Widget? header;

  /// Slivers placed first in the scroll view, before [header].
  final List<Widget> topSlivers;

  /// Shown when the list is empty; defaults to "No products yet."
  final Widget? empty;

  static const loadMoreThreshold = 600.0;
  static const endText = "You've seen everything";

  @override
  ConsumerState<ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends ConsumerState<ProductGrid> {
  final _scroll = ScrollController();

  PagedProducts get _notifier =>
      ref.read(pagedProductsProvider(widget.query).notifier);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.extentAfter >= ProductGrid.loadMoreThreshold) return;
    final paged = ref.read(pagedProductsProvider(widget.query)).value;
    if (paged == null ||
        !paged.hasMore ||
        paged.loadingMore ||
        paged.moreError != null) {
      return;
    }
    _notifier.loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(pagedProductsProvider(widget.query));
    // A short first page may not fill the screen; check once laid out.
    ref.listen(pagedProductsProvider(widget.query), (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeLoadMore();
      });
    });

    final paged = async.value;
    final List<Widget> body;
    if (paged != null) {
      body = paged.items.isEmpty
          ? [_fill(widget.empty ?? const GridMessage(text: 'No products yet.'))]
          : [_grid(paged.items), _footer(paged)];
    } else if (async.hasError) {
      body = [
        _fill(
          GridMessage(
            icon: Icons.error_outline,
            text: ApiException.from(async.error!).message,
            onRetry: () => ref.invalidate(pagedProductsProvider(widget.query)),
          ),
        ),
      ];
    } else {
      body = [_skeletons()];
    }

    return RefreshIndicator(
      onRefresh: () => _notifier.refresh(),
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ...widget.topSlivers,
          if (widget.header != null) SliverToBoxAdapter(child: widget.header),
          ...body,
        ],
      ),
    );
  }

  Widget _fill(Widget child) =>
      SliverFillRemaining(hasScrollBody: false, child: child);

  Widget _layout(SliverChildDelegate delegate) => SliverLayoutBuilder(
        builder: (context, constraints) {
          const spacing = 12.0;
          const padding = 16.0;
          final width = constraints.crossAxisExtent;
          final columns = width >= 600 ? 3 : 2;
          final tile =
              (width - padding * 2 - spacing * (columns - 1)) / columns;
          final text = MediaQuery.textScalerOf(
            context,
          ).scale(ProductCard.textBlockHeight);
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(padding, 8, padding, 8),
            sliver: SliverGrid(
              delegate: delegate,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: spacing,
                crossAxisSpacing: spacing,
                mainAxisExtent: tile + text,
              ),
            ),
          );
        },
      );

  Widget _grid(List<ProductSummary> items) => _layout(
        SliverChildBuilderDelegate(
          (context, i) => ProductCard(
            key: ValueKey(items[i].id),
            product: items[i],
            onTap: () => context.push('/products/${items[i].id}'),
          ),
          childCount: items.length,
        ),
      );

  Widget _skeletons() => _layout(
        SliverChildBuilderDelegate(
          (context, i) => const ProductCardSkeleton(),
          childCount: 6,
        ),
      );

  Widget _footer(Paged<ProductSummary> paged) {
    final Widget child;
    if (paged.moreError != null) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Flexible(child: Text("Couldn't load more")),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _notifier.retryMore(),
            child: const Text('Retry'),
          ),
        ],
      );
    } else if (paged.hasMore) {
      child = const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    } else {
      child = Text(
        ProductGrid.endText,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      sliver: SliverToBoxAdapter(child: child),
    );
  }
}

/// A centred icon and message, with an optional Retry, for grid states.
class GridMessage extends StatelessWidget {
  const GridMessage({
    super.key,
    required this.text,
    this.icon = Icons.inventory_2_outlined,
    this.onRetry,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
