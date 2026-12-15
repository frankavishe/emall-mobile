import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/recent_searches_store.dart';
import '../domain/paged.dart';
import '../domain/product_query.dart';
import '../domain/product_summary.dart';
import 'paged_products_notifier.dart';

part 'search_controller.freezed.dart';
part 'search_controller.g.dart';

/// What the Search screen shows. [query] is the listing on screen: null
/// while the box is empty and nothing is filtered (the recent list shows).
@freezed
abstract class SearchState with _$SearchState {
  const SearchState._();
  const factory SearchState({
    @Default('') String text,
    String? categorySlug,
    int? minPrice,
    int? maxPrice,
    ProductQuery? query,
  }) = _SearchState;

  bool get isFiltered =>
      categorySlug != null || minPrice != null || maxPrice != null;
}

/// Search with a 400 ms debounce, filters and recent searches (FR-012 to
/// FR-015). Named `ProductSearch` because Flutter already has a
/// `SearchController`.
///
/// Each query is its own `pagedProductsProvider` entry. Moving to a new
/// query drops this controller's hold on the old one, which disposes it and
/// cancels its request, so an older keyword's late reply is never shown.
@riverpod
class ProductSearch extends _$ProductSearch {
  static const debounce = Duration(milliseconds: 400);

  /// How long results must stay on screen before their keyword is
  /// remembered, so a pause mid-word ("ca" on the way to "cable") isn't.
  static const settle = Duration(seconds: 2);

  Timer? _timer;
  Timer? _settle;
  ProviderSubscription<AsyncValue<Paged<ProductSummary>>>? _results;

  /// [initialCategory] comes from `/search?category=`: the screen starts on
  /// that category's products, with its chip showing.
  @override
  SearchState build(String? initialCategory) {
    ref.onDispose(() {
      _timer?.cancel();
      _settle?.cancel();
      _results?.close();
    });
    final slug = initialCategory == null || initialCategory.isEmpty
        ? null
        : initialCategory;
    if (slug == null) return const SearchState();
    final query = ProductQuery(categorySlug: slug);
    _watch(query);
    return SearchState(categorySlug: slug, query: query);
  }

  /// The box changed: search after a pause in typing. Clearing the box
  /// applies at once.
  void setText(String text) {
    if (text == state.text) return;
    state = state.copyWith(text: text);
    _timer?.cancel();
    if (text.trim().isEmpty) {
      _apply();
    } else {
      _timer = Timer(debounce, _apply);
    }
  }

  /// The keyboard's search key, or a recent keyword: search now and
  /// remember the keyword.
  void submit([String? text]) {
    if (text != null) state = state.copyWith(text: text);
    _timer?.cancel();
    _apply();
    _remember(state.text);
  }

  /// Sets the filters from the filter sheet; applies at once.
  void setFilters({String? categorySlug, int? minPrice, int? maxPrice}) {
    state = state.copyWith(
      categorySlug: categorySlug,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
    _applyNow();
  }

  void removeCategory() {
    state = state.copyWith(categorySlug: null);
    _applyNow();
  }

  void removePrice() {
    state = state.copyWith(minPrice: null, maxPrice: null);
    _applyNow();
  }

  /// "Clear all": drops the filters and keeps the keyword.
  void clearFilters() {
    state = state.copyWith(categorySlug: null, minPrice: null, maxPrice: null);
    _applyNow();
  }

  void _applyNow() {
    _timer?.cancel();
    _apply();
  }

  void _apply() {
    final s = state;
    final kw = s.text.trim();
    final query = kw.isEmpty && !s.isFiltered
        ? null
        : ProductQuery(
            q: kw.isEmpty ? null : kw,
            categorySlug: s.categorySlug,
            minPrice: s.minPrice,
            maxPrice: s.maxPrice,
          );
    if (query == s.query) return;
    _settle?.cancel();
    _settle = null;
    _results?.close();
    _results = null;
    state = s.copyWith(query: query);
    if (query != null) _watch(query);
  }

  /// Holds [query]'s listing open. Once its results arrive and stay on
  /// screen for [settle], its keyword is remembered (FR-015); moving to
  /// another query first cancels that.
  void _watch(ProductQuery query) {
    final keyword = query.q;
    var started = false;
    _results = ref.listen(pagedProductsProvider(query), (_, next) {
      if (keyword == null || started || !next.hasValue || next.isLoading) {
        return;
      }
      started = true;
      _settle = Timer(settle, () => _remember(keyword));
    }, fireImmediately: true);
  }

  Future<void> _remember(String keyword) async {
    if (keyword.trim().isEmpty) return;
    await ref.read(recentSearchesStoreProvider).add(keyword);
    if (ref.mounted) ref.invalidate(recentSearchesProvider);
  }
}
