import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/domain/shop_summary.dart';

part 'vendor_shops_repository.g.dart';

/// The vendor's shops with their approval status (contracts endpoint 14).
class VendorShopsRepository {
  VendorShopsRepository(this._dio);

  final Dio _dio;

  /// `GET vendor/shops`: a plain, **non-paginated** list. A 403 (the user is
  /// not, or no longer, a vendor) is treated as "no shops". Other failures
  /// throw [ApiException].
  Future<List<ShopSummary>> fetchShops() async {
    try {
      final r = await _dio.get<dynamic>('vendor/shops');
      final data = r.data;
      if (data is! List) return const [];
      return [
        for (final item in data)
          ShopSummary.fromJson((item as Map).cast<String, dynamic>()),
      ];
    } catch (e) {
      final error = ApiException.from(e);
      if (error.kind == ApiErrorKind.forbidden) return const [];
      throw error;
    }
  }
}

@Riverpod(keepAlive: true)
VendorShopsRepository vendorShopsRepository(Ref ref) =>
    VendorShopsRepository(ref.watch(apiClientProvider));
