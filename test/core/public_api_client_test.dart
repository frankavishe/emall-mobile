import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/connectivity/connectivity_provider.dart';
import 'package:mangimall_mobile/core/network/api_client.dart';

import '../helpers/fake_adapter.dart';

void main() {
  late ProviderContainer container;
  late FakeAdapter server;
  late Dio dio;

  void setUpClient(FakeResponse Function(RequestOptions) handler) {
    container = ProviderContainer(
      overrides: [
        connectivityChangesProvider.overrideWith(
          (ref) => const Stream<List<ConnectivityResult>>.empty(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(accessTokenHolderProvider).token = 'secret-access';
    server = FakeAdapter(handler);
    dio = container.read(publicApiClientProvider)..httpClientAdapter = server;
  }

  test('sends X-Client: mobile and never an Authorization header', () async {
    setUpClient((_) => FakeResponse(200, const []));
    await dio.get<dynamic>('catalog/categories');
    final sent = server.requests.single;
    expect(sent.headers['X-Client'], 'mobile');
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });

  test('a 401 is an error, with no refresh and no session end', () async {
    setUpClient((_) => FakeResponse(401, {'detail': 'Token expired'}));
    await expectLater(
      dio.get<dynamic>('catalog/products'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(server.count('POST', 'auth/refresh'), 0);
    expect(server.requests, hasLength(1));
  });

  test('a connection error marks the app offline', () async {
    setUpClient((_) => FakeResponse.error(DioExceptionType.connectionError));
    expect(container.read(isOfflineProvider), isFalse);
    await expectLater(
      dio.get<dynamic>('catalog/products'),
      throwsA(isA<DioException>()),
    );
    expect(container.read(isOfflineProvider), isTrue);
  });
}
