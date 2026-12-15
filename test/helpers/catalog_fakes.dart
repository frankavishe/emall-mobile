import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mangimall_mobile/features/catalog/domain/category.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/categories_provider.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';

ProductSummary product(int id) => ProductSummary(
      id: id,
      name: 'Product $id',
      priceTzs: 1000 * id,
      inStock: true,
      shopName: 'Shop',
    );

Paged<ProductSummary> page(int count, {int? next, Object? moreError}) => Paged(
      items: List.generate(count, (i) => product(i + 1)),
      nextPage: next,
      total: count,
      moreError: moreError,
    );

/// A scripted [PagedProducts] that counts calls instead of fetching, and
/// records every query it was built for.
class FakePaged extends PagedProducts {
  FakePaged(this.initial, {this.queries});

  final Future<Paged<ProductSummary>> Function() initial;
  final List<ProductQuery>? queries;
  int loadMoreCalls = 0;
  int retryCalls = 0;
  int refreshCalls = 0;

  @override
  Future<Paged<ProductSummary>> build(ProductQuery query) {
    queries?.add(query);
    return initial();
  }

  @override
  Future<void> loadMore() async => loadMoreCalls++;

  @override
  Future<void> retryMore() async => retryCalls++;

  @override
  Future<void> refresh() async => refreshCalls++;
}

/// Overrides the catalog providers so screens that show the catalog (Home)
/// resolve at once, without network calls or endless skeleton animations.
List<Override> catalogOverrides({
  List<Category> categories = const [],
  Paged<ProductSummary>? products,
}) =>
    [
      categoriesProvider.overrideWith((_) async => categories),
      pagedProductsProvider.overrideWith2(
        (_) => FakePaged(() async => products ?? page(0)),
      ),
    ];
