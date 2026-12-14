import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/format/color.dart';
import '../../../core/format/money.dart';
import '../../../core/network/api_exception.dart';
import '../domain/catalog_failures.dart';
import '../domain/category.dart';
import '../domain/paged.dart';
import '../domain/product_detail.dart';
import '../domain/product_query.dart';
import '../domain/product_summary.dart';
import '../domain/review.dart';
import '../domain/shop.dart';
import 'catalog_api.dart';
import 'dto/catalog_dtos.dart';

part 'catalog_repository.g.dart';

/// Catalog reads as domain models (data-model.md). Failures throw
/// [ApiException]; a 404 on product, related or shop detail throws
/// [CatalogNotFound]. The server decides visibility, so nothing is filtered
/// here (FR-002).
class CatalogRepository {
  const CatalogRepository(this._api);

  final CatalogApi _api;

  Future<List<Category>> categories() =>
      _guard(() async => (await _api.categories()).map(_category).toList());

  /// One page of products for [query]. A cancelled request throws the
  /// [DioException] of type cancel unchanged, so callers can ignore it.
  Future<Paged<ProductSummary>> products(
    ProductQuery query, {
    int page = 1,
    CancelToken? cancelToken,
  }) =>
      _guard(() async {
        final dto = await _api.products(
          query,
          page: page,
          cancelToken: cancelToken,
        );
        return _page(dto, page, _summary);
      });

  Future<ProductDetail> product(int id) =>
      _guard(() async => _detail(await _api.product(id)), notFound: true);

  Future<List<ProductSummary>> related(int id) => _guard(
        () async => (await _api.related(id)).map(_summary).toList(),
        notFound: true,
      );

  Future<Paged<ShopSummary>> shops({String? q, int page = 1}) => _guard(
        () async =>
            _page(await _api.shops(q: q, page: page), page, _shopSummary),
      );

  Future<ShopProfile> shop(int id) =>
      _guard(() async => _shopProfile(await _api.shop(id)), notFound: true);

  static Future<T> _guard<T>(
    Future<T> Function() call, {
    bool notFound = false,
  }) async {
    try {
      return await call();
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) rethrow;
      if (notFound && e.response?.statusCode == 404) {
        throw const CatalogNotFound();
      }
      throw ApiException.from(e);
    }
  }

  static Paged<T> _page<D, T>(PageDto<D> dto, int page, T Function(D) map) =>
      Paged(
        items: dto.results.map(map).toList(),
        nextPage: dto.next == null ? null : page + 1,
        total: dto.count,
      );

  static Category _category(CategoryDto d) => Category(
        slug: d.slug,
        name: d.name,
        children: (d.children ?? const []).map(_category).toList(),
      );

  static ProductSummary _summary(ProductListItemDto d) => ProductSummary(
        id: d.id,
        name: d.name,
        priceTzs: parseTzs(d.price) ?? 0,
        categorySlug: d.category,
        inStock: d.inStock,
        stockQuantity: d.stockQuantity ?? 0,
        lowStock: d.lowStock,
        shopName: d.shopName,
        shopLogoUrl: d.shopLogoUrl,
        thumbnailUrl: d.thumbnailUrl,
        averageRating: d.averageRating,
        reviewCount: d.reviewCount,
      );

  static ProductDetail _detail(ProductDetailDto d) => ProductDetail(
        id: d.id,
        name: d.name,
        description: d.description ?? '',
        priceTzs: parseTzs(d.price) ?? 0,
        category: d.category == null
            ? null
            : CategoryRef(
                slug: d.category!.slug,
                name: d.category!.name,
                parentSlug: d.category!.parent,
              ),
        inStock: d.stockStatus == 'in_stock',
        shop: ShopRef(
          id: d.shop.id,
          name: d.shop.name,
          businessType: _businessType(d.shop.businessType),
          logoUrl: d.shop.logoUrl,
          primaryColor: parseHexColor(d.shop.primaryColor),
          accentColor: parseHexColor(d.shop.accentColor),
        ),
        images: ([...d.images]
              ..sort((a, b) => a.position.compareTo(b.position)))
            .map(
                (i) => ProductImage(id: i.id, url: i.url, position: i.position))
            .toList(),
        averageRating: d.averageRating,
        reviewCount: d.reviewCount,
        reviews: d.reviews.map(_review).toList(),
      );

  static Review _review(ReviewDto d) => Review(
        id: d.id,
        authorName: d.customerDisplayName,
        rating: d.rating,
        comment:
            (d.comment == null || d.comment!.trim().isEmpty) ? null : d.comment,
        createdAt: d.createdAt.toUtc(),
      );

  static ShopProfile _shopProfile(ShopDto d) => ShopProfile(
        id: d.id,
        name: d.name,
        businessType: _businessType(d.businessType),
        logoUrl: d.logoUrl,
        primaryColor: parseHexColor(d.primaryColor),
        accentColor: parseHexColor(d.accentColor),
        description: d.description ?? '',
      );

  static ShopSummary _shopSummary(ShopDto d) => ShopSummary(
        id: d.id,
        name: d.name,
        businessType: _businessType(d.businessType),
        logoUrl: d.logoUrl,
        primaryColor: parseHexColor(d.primaryColor),
        accentColor: parseHexColor(d.accentColor),
        description: d.description ?? '',
        productCount: d.productCount ?? 0,
        serviceCount: d.serviceCount ?? 0,
      );

  /// `GOODS` / `SERVICES`; anything else is treated as goods.
  static BusinessType _businessType(String? raw) =>
      raw == 'SERVICES' ? BusinessType.services : BusinessType.goods;
}

@Riverpod(keepAlive: true)
CatalogRepository catalogRepository(Ref ref) =>
    CatalogRepository(ref.watch(catalogApiProvider));
