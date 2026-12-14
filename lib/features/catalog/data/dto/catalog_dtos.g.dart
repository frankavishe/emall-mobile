// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryDto _$CategoryDtoFromJson(Map<String, dynamic> json) => CategoryDto(
      name: json['name'] as String,
      slug: json['slug'] as String,
      children: (json['children'] as List<dynamic>?)
          ?.map((e) => CategoryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

CategoryRefDto _$CategoryRefDtoFromJson(Map<String, dynamic> json) =>
    CategoryRefDto(
      name: json['name'] as String,
      slug: json['slug'] as String,
      parent: json['parent'] as String?,
    );

ProductListItemDto _$ProductListItemDtoFromJson(Map<String, dynamic> json) =>
    ProductListItemDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      price: json['price'] as String,
      category: json['category'] as String?,
      inStock: json['in_stock'] as bool,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt(),
      lowStock: json['low_stock'] as bool? ?? false,
      shopName: json['shop_name'] as String,
      shopLogoUrl: json['shop_logo_url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
    );

ProductImageDto _$ProductImageDtoFromJson(Map<String, dynamic> json) =>
    ProductImageDto(
      id: (json['id'] as num).toInt(),
      url: json['url'] as String,
      position: (json['position'] as num).toInt(),
    );

ReviewDto _$ReviewDtoFromJson(Map<String, dynamic> json) => ReviewDto(
      id: (json['id'] as num).toInt(),
      customerDisplayName: json['customer_display_name'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

ShopDto _$ShopDtoFromJson(Map<String, dynamic> json) => ShopDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      businessType: json['business_type'] as String?,
      logoUrl: json['logo_url'] as String?,
      primaryColor: json['primary_color'] as String?,
      accentColor: json['accent_color'] as String?,
      description: json['description'] as String?,
      productCount: (json['product_count'] as num?)?.toInt(),
      serviceCount: (json['service_count'] as num?)?.toInt(),
    );

ProductDetailDto _$ProductDetailDtoFromJson(Map<String, dynamic> json) =>
    ProductDetailDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      price: json['price'] as String,
      category: json['category'] == null
          ? null
          : CategoryRefDto.fromJson(json['category'] as Map<String, dynamic>),
      stockStatus: json['stock_status'] as String,
      shop: ShopDto.fromJson(json['shop'] as Map<String, dynamic>),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => ProductImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) => ReviewDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

PageDto<T> _$PageDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    PageDto<T>(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>).map(fromJsonT).toList(),
    );
