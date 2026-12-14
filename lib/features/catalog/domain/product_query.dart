import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_query.freezed.dart';

enum PriceRangeError { negative, minAboveMax }

/// The key for every product listing (data-model.md): equal queries share
/// one paged list.
@freezed
abstract class ProductQuery with _$ProductQuery {
  const ProductQuery._();
  const factory ProductQuery({
    String? q,
    String? categorySlug,
    int? minPrice,
    int? maxPrice,
    int? shopId,
  }) = _ProductQuery;

  static const pageSize = 20;

  /// Whole shillings, >= 0; when both are set, min <= max (FR-014).
  static PriceRangeError? validate(int? min, int? max) {
    if ((min != null && min < 0) || (max != null && max < 0)) {
      return PriceRangeError.negative;
    }
    if (min != null && max != null && min > max) {
      return PriceRangeError.minAboveMax;
    }
    return null;
  }

  /// True when a category or price filter is set (drives the filter chips).
  bool get isFiltered =>
      categorySlug != null || minPrice != null || maxPrice != null;

  /// The `catalog/products` query, with only the values that are set.
  Map<String, dynamic> toQueryParameters({int page = 1}) {
    final keyword = q?.trim();
    return {
      if (keyword != null && keyword.isNotEmpty) 'q': keyword,
      'category': ?categorySlug,
      'min_price': ?minPrice,
      'max_price': ?maxPrice,
      'shop': ?shopId,
      'page': page,
      'page_size': pageSize,
    };
  }
}
