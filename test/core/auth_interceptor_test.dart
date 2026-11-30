import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/auth_interceptor.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fake_adapter.dart';

class _MockStore extends Mock implements TokenStore {}

const _base = 'https://api.test/api/';

void main() {
  late _MockStore store;
  late AccessTokenHolder tokens;
  late Dio dio;
  late Dio bare;
  late FakeAdapter server;
  late AuthInterceptor interceptor;
  late int sessionEnded;
  late List<String> events;

  /// The backend: `auth/refresh` rotates r1 -> r2 and returns a new access
  /// token. Data endpoints accept only `new-access`.
  FakeResponse Function(RequestOptions) backend({bool refreshOk = true}) {
    return (o) {
      if (o.path == 'auth/refresh') {
        events.add('refresh');
        if (!refreshOk) {
          return FakeResponse(401, {'detail': 'Token is blacklisted'});
        }
        return FakeResponse(200, {'access': 'new-access', 'refresh': 'r2'});
      }
      if (o.path == 'auth/login') {
        return FakeResponse(401, {'detail': 'Invalid email or password.'});
      }
      final auth = o.headers['Authorization'];
      if (auth == 'Bearer new-access') {
        events.add('ok ${o.path}');
        return FakeResponse(200, {'path': o.path});
      }
      return FakeResponse(401, {'detail': 'Token expired'});
    };
  }

  void setUpClient(FakeResponse Function(RequestOptions) handler) {
    server = FakeAdapter(handler);
    bare = Dio(BaseOptions(baseUrl: _base))..httpClientAdapter = server;
    interceptor = AuthInterceptor(
      tokens: tokens,
      store: store,
      bareDio: bare,
      onSessionEnded: () => sessionEnded++,
    );
    dio = Dio(BaseOptions(baseUrl: _base))
      ..httpClientAdapter = server
      ..interceptors.add(interceptor);
  }

  setUp(() {
    store = _MockStore();
    tokens = AccessTokenHolder()..token = 'old-access';
    sessionEnded = 0;
    events = [];
    when(() => store.readRefresh()).thenAnswer((_) async => 'r1');
    when(() => store.writeRefresh(any())).thenAnswer((inv) async {
      events.add('store ${inv.positionalArguments.first}');
    });
    when(() => store.clear()).thenAnswer((_) async {});
  });

  test('(a) attaches the bearer header', () async {
    tokens.token = 'new-access';
    setUpClient(backend());
    await dio.get<dynamic>('catalog/products');
    expect(
      server.requests.single.headers['Authorization'],
      'Bearer new-access',
    );
  });

  test('(b) three concurrent 401s trigger exactly one refresh', () async {
    setUpClient(backend());
    final results = await Future.wait([
      dio.get<dynamic>('a'),
      dio.get<dynamic>('b'),
      dio.get<dynamic>('c'),
    ]);
    expect(server.count('POST', 'auth/refresh'), 1);
    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(tokens.token, 'new-access');
    for (final p in ['a', 'b', 'c']) {
      final retried = server.requests.where(
        (r) => r.path == p && r.headers['Authorization'] == 'Bearer new-access',
      );
      expect(retried, hasLength(1), reason: p);
    }
  });

  test('(c) rotated refresh token is stored before waiters resume', () async {
    setUpClient(backend());
    await Future.wait([dio.get<dynamic>('a'), dio.get<dynamic>('b')]);
    final storeIdx = events.indexOf('store r2');
    expect(storeIdx, greaterThan(events.indexOf('refresh')));
    expect(storeIdx, lessThan(events.indexOf('ok a')));
    expect(storeIdx, lessThan(events.indexOf('ok b')));
    verify(() => store.writeRefresh('r2')).called(1);
  });

  test('(d) failed refresh ends the session and clears the store', () async {
    setUpClient(backend(refreshOk: false));
    await expectLater(
      dio.get<dynamic>('a'),
      throwsA(isA<DioException>().having(
        (e) => e.response?.statusCode,
        'status',
        401,
      )),
    );
    expect(sessionEnded, 1);
    expect(tokens.token, isNull);
    verify(() => store.clear()).called(1);
  });

  test('(e) a 401 from auth/* credential endpoints never refreshes', () async {
    setUpClient(backend());
    await expectLater(
      dio.post<dynamic>('auth/login', data: {'email': 'a', 'password': 'b'}),
      throwsA(isA<DioException>()),
    );
    expect(server.count('POST', 'auth/refresh'), 0);
    expect(sessionEnded, 0);
  });
}
