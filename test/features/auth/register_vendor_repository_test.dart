import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/core/network/auth_interceptor.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mangimall_mobile/features/auth/data/auth_api.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/auth/data/dto/auth_dtos.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_adapter.dart';

class MockTokenStore extends Mock implements TokenStore {}

/// T058: endpoint 3. 201 is a new account, 200 an existing customer upgrade.
void main() {
  late MockTokenStore store;
  late AccessTokenHolder tokens;
  late FakeAdapter adapter;

  const request = RegisterVendorRequest(
    name: 'Ama',
    email: 'ama@example.com',
    password: 'longenough1',
    shopName: "Ama's Shop",
    businessType: BusinessType.services,
  );

  Map<String, dynamic> body() => {
        'access': 'access-1',
        'refresh': 'refresh-1',
        'user': {
          'id': 12,
          'name': 'Ama',
          'email': 'ama@example.com',
          'role': 'CUSTOMER',
          'roles': ['CUSTOMER', 'VENDOR'],
          'date_joined': '2026-11-30T08:00:00Z',
        },
        'shops': [
          {'id': 3, 'name': "Ama's Shop", 'status': 'PENDING'},
        ],
      };

  AuthRepository repoReturning(FakeResponse response) {
    adapter = FakeAdapter((_) => response);
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api/'))
      ..httpClientAdapter = adapter;
    return AuthRepository(api: AuthApi(dio), store: store, tokens: tokens);
  }

  setUp(() {
    store = MockTokenStore();
    tokens = AccessTokenHolder();
    when(() => store.writeRefresh(any())).thenAnswer((_) async {});
  });

  test('sends snake_case fields and stores the session (201)', () async {
    final repo = repoReturning(FakeResponse(201, body()));
    final res = await repo.registerVendor(request);

    final sent = adapter.requests.single;
    expect(sent.path, 'auth/register/vendor');
    expect(sent.data, {
      'name': 'Ama',
      'email': 'ama@example.com',
      'password': 'longenough1',
      'shop_name': "Ama's Shop",
      'business_type': 'SERVICES',
    });
    expect(res.wasUpgrade, isFalse);
    expect(res.user.isVendor, isTrue);
    verify(() => store.writeRefresh('refresh-1')).called(1);
    expect(tokens.token, 'access-1');
  });

  test('a 200 response is an upgrade', () async {
    final repo = repoReturning(FakeResponse(200, body()));
    final res = await repo.registerVendor(request);
    expect(res.wasUpgrade, isTrue);
  });

  test('a 400 surfaces shop_name field errors and stores nothing', () async {
    final repo = repoReturning(FakeResponse(400, {
      'shop_name': ['A shop with this name already exists.'],
    }));
    await expectLater(
      repo.registerVendor(request),
      throwsA(isA<ApiException>().having(
        (e) => e.fieldError('shop_name'),
        'shop_name',
        'A shop with this name already exists.',
      )),
    );
    verifyNever(() => store.writeRefresh(any()));
    expect(tokens.token, isNull);
  });
}
