import 'package:freezed_annotation/freezed_annotation.dart';

import 'category.dart';
import 'review.dart';
import 'shop.dart';

part 'product_detail.freezed.dart';

@freezed
abstract class ProductImage with _$ProductImage {
  const factory ProductImage({
    required int id,
    required String url,
    required int position,
  }) = _ProductImage;
}

/// The product page (data-model.md). [images] are sorted by position and
/// [reviews] are newest first, as received. There is no stock count.
@freezed
abstract class ProductDetail with _$ProductDetail {
  const factory ProductDetail({
    required int id,
    required String name,
    @Default('') String description,
    required int priceTzs,
    CategoryRef? category,
    required bool inStock,
    required ShopRef shop,
    @Default(<ProductImage>[]) List<ProductImage> images,
    double? averageRating,
    @Default(0) int reviewCount,
    @Default(<Review>[]) List<Review> reviews,
  }) = _ProductDetail;
}
