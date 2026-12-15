import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/catalog_repository.dart';
import '../domain/paged.dart';
import '../domain/product_query.dart';
import '../domain/product_summary.dart';
import 'no_retry.dart';

part 'paged_products_notifier.g.dart';

/// One paged product listing per [ProductQuery] (research R3,
/// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
/// for an older search can never overwrite a newer one.
@Riverpod(retry: noRetry)
class PagedProducts extends _$PagedProducts {
  CatalogRepository get _repo => ref.read(catalogRepositoryProvider);

  bool _loadingMore = false;

  /// The first page's request is cancelled when this listing is dropped,
  /// e.g. when a newer search keyword replaces it (FR-012).
  @override
  Future<Paged<ProductSummary>> build(ProductQuery query) {
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    return _repo.products(query, cancelToken: cancel);
  }

  /// Appends the next page. Single-flight: ignored while a load is running
  /// or at the end of the list. Items already shown (by id) are dropped.
  Future<void> loadMore() async {
    final current = state.value;
    if (_loadingMore || current == null || !current.hasMore) return;
    if (state.isLoading) return;
    _loadingMore = true;
    state = AsyncData(current.copyWith(loadingMore: true, moreError: null));
    try {
      final next = await _repo.products(query, page: current.nextPage!);
      if (!ref.mounted) return;
      final seen = {for (final p in current.items) p.id};
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next.items.where((p) => seen.add(p.id))],
          nextPage: next.nextPage,
          total: next.total,
          loadingMore: false,
          moreError: null,
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(loadingMore: false, moreError: e));
    } finally {
      _loadingMore = false;
    }
  }

  /// Retry after a failed [loadMore].
  Future<void> retryMore() => loadMore();

  /// Pull to refresh: reloads page 1. The old items stay visible until it
  /// completes (setting loading keeps the previous value).
  Future<void> refresh() async {
    state = const AsyncLoading<Paged<ProductSummary>>();
    final result = await AsyncValue.guard(() => _repo.products(query));
    if (ref.mounted) state = result;
  }
}
