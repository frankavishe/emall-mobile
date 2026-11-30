import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/auth_interceptor.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mangimall_mobile/features/auth/data/auth_api.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthApi extends Mock implements AuthApi {}

class MockTokenStore extends Mock implements TokenStore {}

/// T046/T047: sign-out is best effort on the server and always wipes the
/// device (US2-5/6, SC-005).
void main() {
  late MockAuthApi api;
  late MockTokenStore store;
  late AccessTokenHolder tokens;
  late AuthRepository repo;

  setUp(() {
    api = MockAuthApi();
    store = MockTokenStore();
    tokens = AccessTokenHolder()..token = 'access-1';
    when(store.readRefresh).thenAnswer((_) async => 'refresh-1');
    when(store.clear).thenAnswer((_) async {});
    repo = AuthRepository(api: api, store: store, tokens: tokens);
  });

  test('posts auth/logout with the refresh token, then wipes', () async {
    when(() => api.logout(any())).thenAnswer((_) async {});
    await repo.logout();
    verify(() => api.logout('refresh-1')).called(1);
    verify(store.clear).called(1);
    expect(tokens.token, isNull);
  });

  test('a network error still wipes the device', () async {
    when(() => api.logout(any())).thenThrow(DioException(
      requestOptions: RequestOptions(path: 'auth/logout'),
      type: DioExceptionType.connectionError,
    ));
    await repo.logout();
    verify(store.clear).called(1);
    expect(tokens.token, isNull);
  });

  test('no stored token skips the server call and still wipes', () async {
    when(store.readRefresh).thenAnswer((_) async => null);
    await repo.logout();
    verifyNever(() => api.logout(any()));
    verify(store.clear).called(1);
  });
}
