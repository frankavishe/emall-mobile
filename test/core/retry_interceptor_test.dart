import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/retry_interceptor.dart';

import '../helpers/fake_adapter.dart';

void main() {
  late Dio dio;
  late FakeAdapter server;

  void setUpClient(FakeResponse Function(RequestOptions) handler) {
    server = FakeAdapter(handler);
    dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/'))
      ..httpClientAdapter = server;
    dio.interceptors.add(RetryInterceptor(
      dio: dio,
      delays: const [Duration(milliseconds: 1), Duration(milliseconds: 2)],
    ));
  }

  test('default backoff is 0.5 s then 1.5 s', () {
    expect(RetryInterceptor(dio: Dio()).delays, const [
      Duration(milliseconds: 500),
      Duration(milliseconds: 1500),
    ]);
  });

  for (final type in [
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
  ]) {
    test('GET is retried up to 2 times on ${type.name}', () async {
      setUpClient((_) => FakeResponse.error(type));
      await expectLater(dio.get<dynamic>('x'), throwsA(isA<DioException>()));
      expect(server.requests, hasLength(3));
    });
  }

  test('GET succeeds when a retry succeeds', () async {
    var n = 0;
    setUpClient((_) => ++n < 2
        ? FakeResponse.error(DioExceptionType.connectionError)
        : FakeResponse(200, {'ok': true}));
    final res = await dio.get<dynamic>('x');
    expect(res.statusCode, 200);
    expect(server.requests, hasLength(2));
  });

  test('HEAD is retried', () async {
    setUpClient((_) => FakeResponse.error(DioExceptionType.connectionError));
    await expectLater(dio.head<dynamic>('x'), throwsA(isA<DioException>()));
    expect(server.requests, hasLength(3));
  });

  for (final method in ['POST', 'PATCH', 'PUT', 'DELETE']) {
    test('$method is never retried', () async {
      setUpClient((_) => FakeResponse.error(DioExceptionType.connectionError));
      await expectLater(
        dio.request<dynamic>('x', options: Options(method: method)),
        throwsA(isA<DioException>()),
      );
      expect(server.requests, hasLength(1));
    });
  }

  for (final status in [400, 404, 500, 503]) {
    test('HTTP $status is never retried', () async {
      setUpClient((_) => FakeResponse(status, {'detail': 'nope'}));
      await expectLater(dio.get<dynamic>('x'), throwsA(isA<DioException>()));
      expect(server.requests, hasLength(1));
    });
  }
}
