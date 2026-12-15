import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/catalog_repository.dart';
import '../domain/product_detail.dart';
import '../domain/product_summary.dart';
import 'no_retry.dart';

part 'product_providers.g.dart';

/// One product page. Throws `CatalogNotFound` when the product is gone or
/// unpublished (FR-011). Disposed when the page closes, so reopening it
/// fetches fresh data.
@Riverpod(retry: noRetry)
Future<ProductDetail> productDetail(Ref ref, int id) =>
    ref.watch(catalogRepositoryProvider).product(id);

/// The related products shown under a product (FR-009). The page hides the
/// row when this fails or is empty.
@Riverpod(retry: noRetry)
Future<List<ProductSummary>> relatedProducts(Ref ref, int id) =>
    ref.watch(catalogRepositoryProvider).related(id);
