import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_summary.freezed.dart';

/// The stock badge on a product card (data-model.md).
@freezed
sealed class StockBadge with _$StockBadge {
  const factory StockBadge.none() = NoStockBadge;
  const factory StockBadge.outOfStock() = OutOfStockBadge;

  /// "Only [left] left".
  const factory StockBadge.lowStock(int left) = LowStockBadge;
}

/// A product in a grid or the related row.
@freezed
abstract class ProductSummary with _$ProductSummary {
  const ProductSummary._();
  const factory ProductSummary({
    required int id,
    required String name,
    required int priceTzs,
    String? categorySlug,
    required bool inStock,
    @Default(0) int stockQuantity,
    @Default(false) bool lowStock,
    required String shopName,
    String? shopLogoUrl,
    String? thumbnailUrl,
    double? averageRating,
    @Default(0) int reviewCount,
  }) = _ProductSummary;

  StockBadge get stockBadge {
    if (!inStock) return const StockBadge.outOfStock();
    if (lowStock) return StockBadge.lowStock(stockQuantity);
    return const StockBadge.none();
  }
}
