import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/vendor_status/data/vendor_shops_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  VendorShopsRepository repoWith(FakeResponse response) {
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api/'))
      ..httpClientAdapter = FakeAdapter((_) => response);
    return VendorShopsRepository(dio);
  }

  test('parses the non-paginated list, including status_reason', () async {
    final repo = repoWith(FakeResponse(200, [
      {
        'id': 3,
        'name': "Ama's Shop",
        'status': 'REJECTED',
        'status_reason': 'Missing licence.',
        'business_type': 'SERVICES',
        'logo_url': null,
      },
      {'id': 4, 'name': 'Second', 'status': 'APPROVED'},
    ]));
    final shops = await repo.fetchShops();
    expect(shops, hasLength(2));
    expect(shops.first.status, ShopStatus.rejected);
    expect(shops.first.statusReason, 'Missing licence.');
    expect(shops.first.businessType, BusinessType.services);
    expect(shops.last.status, ShopStatus.approved);
  });

  test('requests vendor/shops with no trailing slash', () async {
    final adapter = FakeAdapter((_) => FakeResponse(200, []));
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api/'))
      ..httpClientAdapter = adapter;
    await VendorShopsRepository(dio).fetchShops();
    expect(adapter.requests.single.path, 'vendor/shops');
  });

  test('a 403 is treated as no shops', () async {
    final repo = repoWith(FakeResponse(403, {'detail': 'Forbidden.'}));
    expect(await repo.fetchShops(), isEmpty);
  });

  test('other failures throw ApiException', () async {
    final repo = repoWith(FakeResponse(500, {'detail': 'Boom'}));
    expect(repo.fetchShops(), throwsA(isA<ApiException>()));
  });
}
