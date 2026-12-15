import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/category.dart';
import '../domain/product_query.dart';
import 'categories_provider.dart';

/// The search filters the sheet edits (FR-013).
typedef SearchFilters = ({String? categorySlug, int? minPrice, int? maxPrice});

/// Opens the filter sheet. Returns the new filters on Apply, or null when
/// it is dismissed.
Future<SearchFilters?> showFilterSheet(
  BuildContext context,
  SearchFilters current,
) => showModalBottomSheet<SearchFilters>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => FilterSheet(initial: current),
);

/// Category (one, top-level or sub-category) and price range, with
/// validation (FR-014): an invalid range is explained and can't be applied.
class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final SearchFilters initial;

  static const minAboveMaxText = "Minimum price can't be more than the maximum";
  static const negativeText = "Prices can't be negative";

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  /// "All categories" in the radio group (a radio value can't be null here).
  static const _all = '';

  late String _category = widget.initial.categorySlug ?? _all;
  late final _min = TextEditingController(
    text: widget.initial.minPrice?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.initial.maxPrice?.toString() ?? '',
  );

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  static int? _parse(TextEditingController c) => int.tryParse(c.text.trim());

  String? get _error =>
      switch (ProductQuery.validate(_parse(_min), _parse(_max))) {
        PriceRangeError.negative => FilterSheet.negativeText,
        PriceRangeError.minAboveMax => FilterSheet.minAboveMaxText,
        null => null,
      };

  void _reset() => setState(() {
    _category = _all;
    _min.clear();
    _max.clear();
  });

  void _apply() => Navigator.of(context).pop<SearchFilters>((
    categorySlug: _category == _all ? null : _category,
    minPrice: _parse(_min),
    maxPrice: _parse(_max),
  ));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    final categories = ref.watch(categoriesProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Filters', style: theme.textTheme.titleLarge),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                _heading(context, 'Price (TZS)'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _priceField(_min, 'Minimum')),
                      const SizedBox(width: 12),
                      Expanded(child: _priceField(_max, 'Maximum')),
                    ],
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      error,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                _heading(context, 'Category'),
                RadioGroup<String>(
                  groupValue: _category,
                  onChanged: (v) => setState(() => _category = v ?? _all),
                  child: Column(
                    children: [
                      const RadioListTile<String>(
                        value: _all,
                        title: Text('All categories'),
                      ),
                      ...switch (categories) {
                        AsyncData(:final value) => value.map(_parent),
                        AsyncError() => [
                          ListTile(
                            title: const Text("Couldn't load categories"),
                            trailing: TextButton(
                              onPressed: () =>
                                  ref.invalidate(categoriesProvider),
                              child: const Text('Retry'),
                            ),
                          ),
                        ],
                        _ => [
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        ],
                      },
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                TextButton(onPressed: _reset, child: const Text('Reset')),
                const Spacer(),
                FilledButton(
                  onPressed: error == null ? _apply : null,
                  child: const Text('Apply'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _priceField(TextEditingController c, String label) => TextField(
    controller: c,
    keyboardType: TextInputType.number,
    // A minus sign is let through so a negative is explained, not
    // silently dropped.
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*'))],
    decoration: InputDecoration(
      labelText: label,
      prefixText: 'TZS ',
      border: const OutlineInputBorder(),
    ),
    onChanged: (_) => setState(() {}),
  );

  /// A parent category: a radio when it has no children, otherwise an
  /// expandable group with the parent itself first.
  Widget _parent(Category c) {
    if (c.children.isEmpty) {
      return RadioListTile<String>(value: c.slug, title: Text(c.name));
    }
    final selectedInside =
        _category == c.slug ||
        c.children.any((child) => child.slug == _category);
    return ExpansionTile(
      title: Text(c.name),
      initiallyExpanded: selectedInside,
      childrenPadding: const EdgeInsets.only(left: 16),
      children: [
        RadioListTile<String>(value: c.slug, title: Text('All ${c.name}')),
        for (final child in c.children)
          RadioListTile<String>(value: child.slug, title: Text(child.name)),
      ],
    );
  }
}

/// The category name for [slug] anywhere in [tree], or null.
String? categoryName(List<Category> tree, String slug) {
  for (final c in tree) {
    if (c.slug == slug) return c.name;
    for (final child in c.children) {
      if (child.slug == slug) return child.name;
    }
  }
  return null;
}
