import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/product_query.dart';
import 'dto/catalog_dtos.dart';

part 'catalog_api.g.dart';

/// The six public catalog GETs (contracts/catalog-api.md), sent through
/// [publicApiClient] with no token. Paths have no trailing slash. Errors are
/// [DioException]s; the repository maps them.
class CatalogApi {
  const CatalogApi(this._dio);

  final Dio _dio;

  /// §1
  Future<List<CategoryDto>> categories() async {
    final res = await _dio.get<dynamic>(
      'catalog/categories',
      queryParameters: {'kind': 'PRODUCT'},
    );
    return _list(res.data).map(CategoryDto.fromJson).toList();
  }

  /// §2
  Future<PageDto<ProductListItemDto>> products(
    ProductQuery query, {
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final res = await _dio.get<dynamic>(
      'catalog/products',
      queryParameters: query.toQueryParameters(page: page),
      cancelToken: cancelToken,
    );
    return PageDto.fromJson(
      _map(res.data),
      (j) => ProductListItemDto.fromJson(j! as Map<String, dynamic>),
    );
  }

  /// §3
  Future<ProductDetailDto> product(int id) async {
    final res = await _dio.get<dynamic>('catalog/products/$id');
    return ProductDetailDto.fromJson(_map(res.data));
  }

  /// §4
  Future<List<ProductListItemDto>> related(int id) async {
    final res = await _dio.get<dynamic>('catalog/products/$id/related');
    return _list(res.data).map(ProductListItemDto.fromJson).toList();
  }

  /// §5
  Future<PageDto<ShopDto>> shops({String? q, int page = 1}) async {
    final keyword = q?.trim();
    final res = await _dio.get<dynamic>(
      'catalog/shops',
      queryParameters: {
        if (keyword != null && keyword.isNotEmpty) 'q': keyword,
        'page': page,
        'page_size': ProductQuery.pageSize,
      },
    );
    return PageDto.fromJson(
      _map(res.data),
      (j) => ShopDto.fromJson(j! as Map<String, dynamic>),
    );
  }

  /// §6
  Future<ShopDto> shop(int id) async {
    final res = await _dio.get<dynamic>('catalog/shops/$id');
    return ShopDto.fromJson(_map(res.data));
  }

  static Map<String, dynamic> _map(Object? data) =>
      (data as Map).cast<String, dynamic>();

  static Iterable<Map<String, dynamic>> _list(Object? data) =>
      (data as List).map((e) => (e as Map).cast<String, dynamic>());
}

@Riverpod(keepAlive: true)
CatalogApi catalogApi(Ref ref) =>
    CatalogApi(ref.watch(publicApiClientProvider));
