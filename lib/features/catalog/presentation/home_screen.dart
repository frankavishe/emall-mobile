import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/shells/sign_in_prompt.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../../core/widgets/skeleton.dart';
import '../domain/product_query.dart';
import 'categories_provider.dart';
import 'widgets/product_grid.dart';

/// The shopper Home tab (US1): a search entry, top-level category chips and
/// the newest products, for guests and signed-in shoppers alike.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const emptyText = 'No products yet. Check back soon.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProductGrid(
        query: const ProductQuery(),
        topSlivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: const BrandLogo(height: 28),
            actions: [
              IconButton(
                icon: const Icon(Icons.storefront_outlined),
                tooltip: 'Shops',
                onPressed: () => context.push(Routes.shops),
              ),
              GuestAware(
                signedIn: (_) => const SizedBox.shrink(),
                // `go`, not `push`: see SignInPrompt.
                guest: (context) => TextButton(
                  onPressed: () =>
                      context.go('${Routes.signIn}?from=${Routes.shopHome}'),
                  child: const Text('Sign in'),
                ),
              ),
              const SizedBox(width: 4),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(64),
              child: _SearchEntry(),
            ),
          ),
        ],
        header: const _CategoryChips(),
        empty: const GridMessage(text: emptyText),
      ),
    );
  }
}

/// A read-only search field that opens the Search screen.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Semantics(
        button: true,
        label: 'Search products',
        excludeSemantics: true,
        child: Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            key: const Key('home-search'),
            borderRadius: BorderRadius.circular(24),
            onTap: () => context.push(Routes.search),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(Icons.search, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search products',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A horizontal row of the top-level categories. Hidden on error or when
/// there are none: the grid below shows its own error.
class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriesProvider);
    final categories = async.value;
    if (categories == null && async.isLoading) {
      return SizedBox(
        height: 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, _) =>
              const SkeletonBox(width: 88, height: 40, radius: 8),
        ),
      );
    }
    if (categories == null || categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          return Center(
            child: ChoiceChip(
              label: Text(c.name),
              selected: false,
              onSelected: (_) =>
                  context.push(Routes.categoryPath(c.slug, name: c.name)),
            ),
          );
        },
      ),
    );
  }
}
