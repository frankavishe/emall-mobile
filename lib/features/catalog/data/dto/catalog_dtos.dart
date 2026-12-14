import 'package:json_annotation/json_annotation.dart';

part 'catalog_dtos.g.dart';

// Wire shapes of the public catalog endpoints (contracts/catalog-api.md),
// mirrored exactly; field names map to snake_case via build.yaml. The
// repository turns them into domain models.

/// §1 `catalog/categories`: top level with `children`; children have none.
@JsonSerializable(createToJson: false)
class CategoryDto {
  const CategoryDto({required this.name, required this.slug, this.children});

  final String name;
  final String slug;
  final List<CategoryDto>? children;

  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryDtoFromJson(json);
}

/// The category in a product detail; [parent] is the parent's slug.
@JsonSerializable(createToJson: false)
class CategoryRefDto {
  const CategoryRefDto({required this.name, required this.slug, this.parent});

  final String name;
  final String slug;
  final String? parent;

  factory CategoryRefDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryRefDtoFromJson(json);
}

/// §2 `catalog/products` results and §4 related items.
@JsonSerializable(createToJson: false)
class ProductListItemDto {
  const ProductListItemDto({
    required this.id,
    required this.name,
    required this.price,
    this.category,
    required this.inStock,
    this.stockQuantity,
    this.lowStock = false,
    required this.shopName,
    this.shopLogoUrl,
    this.thumbnailUrl,
    this.averageRating,
    this.reviewCount = 0,
  });

  final int id;
  final String name;

  /// A decimal string such as `"9500.00"`.
  final String price;
  final String? category;
  final bool inStock;
  final int? stockQuantity;
  final bool lowStock;
  final String shopName;
  final String? shopLogoUrl;
  final String? thumbnailUrl;
  final double? averageRating;
  final int reviewCount;

  factory ProductListItemDto.fromJson(Map<String, dynamic> json) =>
      _$ProductListItemDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class ProductImageDto {
  const ProductImageDto({
    required this.id,
    required this.url,
    required this.position,
  });

  final int id;
  final String url;
  final int position;

  factory ProductImageDto.fromJson(Map<String, dynamic> json) =>
      _$ProductImageDtoFromJson(json);
}

/// `ReviewDisplaySerializer`.
@JsonSerializable(createToJson: false)
class ReviewDto {
  const ReviewDto({
    required this.id,
    required this.customerDisplayName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  final int id;
  final String customerDisplayName;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  factory ReviewDto.fromJson(Map<String, dynamic> json) =>
      _$ReviewDtoFromJson(json);
}

/// A shop in a product detail (§3), the shop list (§5, with the counts and
/// description) or the shop profile (§6, with the description).
@JsonSerializable(createToJson: false)
class ShopDto {
  const ShopDto({
    required this.id,
    required this.name,
    this.businessType,
    this.logoUrl,
    this.primaryColor,
    this.accentColor,
    this.description,
    this.productCount,
    this.serviceCount,
  });

  final int id;
  final String name;
  final String? businessType;
  final String? logoUrl;
  final String? primaryColor;
  final String? accentColor;
  final String? description;
  final int? productCount;
  final int? serviceCount;

  factory ShopDto.fromJson(Map<String, dynamic> json) =>
      _$ShopDtoFromJson(json);
}

/// §3 `catalog/products/{id}`.
@JsonSerializable(createToJson: false)
class ProductDetailDto {
  const ProductDetailDto({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.category,
    required this.stockStatus,
    required this.shop,
    this.images = const [],
    this.averageRating,
    this.reviewCount = 0,
    this.reviews = const [],
  });

  final int id;
  final String name;
  final String? description;
  final String price;
  final CategoryRefDto? category;

  /// `in_stock` or `out_of_stock`.
  final String stockStatus;
  final ShopDto shop;
  final List<ProductImageDto> images;
  final double? averageRating;
  final int reviewCount;
  final List<ReviewDto> reviews;

  factory ProductDetailDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailDtoFromJson(json);
}

/// DRF page-number pagination.
@JsonSerializable(createToJson: false, genericArgumentFactories: true)
class PageDto<T> {
  const PageDto({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  factory PageDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PageDtoFromJson(json, fromJsonT);
}
