import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/money.dart';
import '../data/recent_searches_store.dart';
import 'categories_provider.dart';
import 'filter_sheet.dart';
import 'search_controller.dart';
import 'widgets/product_grid.dart';

/// Product search (US3): a debounced keyword box, the filter sheet with
/// removable chips, and recent searches while the box is empty (FR-012 to
/// FR-015). [initialCategory] comes from `/search?category=`.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialCategory});

  final String? initialCategory;

  static const noMatchHint = 'Check the spelling or clear filters';

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();

  ProductSearchProvider get _provider =>
      productSearchProvider(widget.initialCategory);
  ProductSearch get _search => ref.read(_provider.notifier);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clearText() {
    _text.clear();
    _search.setText('');
  }

  void _useRecent(String keyword) {
    _text.value = TextEditingValue(
      text: keyword,
      selection: TextSelection.collapsed(offset: keyword.length),
    );
    FocusScope.of(context).unfocus();
    _search.submit(keyword);
  }

  Future<void> _openFilters(SearchState s) async {
    // Otherwise focus returns to the search box when the sheet closes and
    // the keyboard pops up over the results.
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showFilterSheet(context, (
      categorySlug: s.categorySlug,
      minPrice: s.minPrice,
      maxPrice: s.maxPrice,
    ));
    if (result == null || !mounted) return;
    _search.setFilters(
      categorySlug: result.categorySlug,
      minPrice: result.minPrice,
      maxPrice: result.maxPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(_provider);
    final query = s.query;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _text,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search products',
            border: InputBorder.none,
          ),
          onChanged: (t) {
            _search.setText(t);
            setState(() {}); // shows or hides the clear button
          },
          onSubmitted: (_) => _search.submit(),
        ),
        actions: [
          if (_text.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Clear search',
              onPressed: () => setState(_clearText),
            ),
          IconButton(
            tooltip: 'Filters',
            onPressed: () => _openFilters(s),
            icon: Badge(
              isLabelVisible: s.isFiltered,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: query == null
          ? _RecentSearches(onUse: _useRecent)
          : ProductGrid(
              key: ValueKey(query),
              query: query,
              header: s.isFiltered
                  ? _FilterChips(provider: _provider, state: s)
                  : null,
              empty: _NoMatch(keyword: query.q, filtered: s.isFiltered),
            ),
    );
  }
}

/// Recent keywords, newest first, each removable, with "Clear".
class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.onUse});

  final ValueChanged<String> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final recent = ref.watch(recentSearchesProvider).value ?? const [];
    final store = ref.read(recentSearchesStoreProvider);
    Future<void> change(Future<void> Function() edit) async {
      await edit();
      ref.invalidate(recentSearchesProvider);
    }

    if (recent.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Search by product name or description',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Recent searches',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              TextButton(
                onPressed: () => change(store.clear),
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        for (final kw in recent)
          ListTile(
            key: ValueKey(kw),
            leading: const Icon(Icons.history),
            title: Text(kw),
            onTap: () => onUse(kw),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Remove $kw',
              onPressed: () => change(() => store.remove(kw)),
            ),
          ),
      ],
    );
  }
}

/// The active filters as removable chips, plus "Clear all" (FR-013).
class _FilterChips extends ConsumerWidget {
  const _FilterChips({required this.provider, required this.state});

  final ProductSearchProvider provider;
  final SearchState state;

  static String priceLabel(int? min, int? max) {
    if (min != null && max != null) {
      return '${formatTzs(min)} – ${formatTzs(max)}';
    }
    if (min != null) return 'From ${formatTzs(min)}';
    return 'Up to ${formatTzs(max)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(provider.notifier);
    final slug = state.categorySlug;
    final tree = ref.watch(categoriesProvider).value ?? const [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (slug != null)
            InputChip(
              label: Text(categoryName(tree, slug) ?? slug),
              onDeleted: notifier.removeCategory,
              deleteButtonTooltipMessage: 'Remove category filter',
            ),
          if (state.minPrice != null || state.maxPrice != null)
            InputChip(
              label: Text(priceLabel(state.minPrice, state.maxPrice)),
              onDeleted: notifier.removePrice,
              deleteButtonTooltipMessage: 'Remove price filter',
            ),
          TextButton(
            onPressed: notifier.clearFilters,
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }
}

/// No results: `No products match "<kw>"` and a hint.
class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.keyword, required this.filtered});

  final String? keyword;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kw = keyword;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              kw == null
                  ? 'No products match these filters'
                  : 'No products match "$kw"',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              SearchScreen.noMatchHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
