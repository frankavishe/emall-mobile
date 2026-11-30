import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/redacting_log_interceptor.dart';

import '../helpers/fake_adapter.dart';

void main() {
  group('RedactingLogInterceptor', () {
    test('masks the Authorization header', () {
      final out = RedactingLogInterceptor.redactHeaders({
        'Authorization': 'Bearer secret-access',
        'X-Client': 'mobile',
      });
      expect(out['Authorization'], '***');
      expect(out['X-Client'], 'mobile');
    });

    test('masks every sensitive JSON key, at any depth', () {
      final out = RedactingLogInterceptor.redactBody({
        'email': 'a@b.co',
        'password': 'p@ss',
        'new_password': 'n3w',
        'code': '123456',
        'refresh': 'r-token',
        'access': 'a-token',
        'phone': '+255700000000',
        'msisdn': '255700000000',
        'user': {'name': 'Ama', 'phone': '+255711111111'},
      }) as Map;
      for (final key in [
        'password',
        'new_password',
        'code',
        'refresh',
        'access',
        'phone',
        'msisdn',
      ]) {
        expect(out[key], '***', reason: key);
      }
      expect(out['email'], 'a@b.co');
      expect((out['user'] as Map)['phone'], '***');
      expect((out['user'] as Map)['name'], 'Ama');
    });

    test('masks keys inside JSON string bodies', () {
      final out = RedactingLogInterceptor.redactBody(
        '{"email":"a@b.co","password":"p@ss"}',
      ) as String;
      expect(out, isNot(contains('p@ss')));
      expect(out, contains('a@b.co'));
    });

    test('skips multipart bodies', () {
      final form = FormData.fromMap({'avatar': 'raw-bytes', 'code': '123456'});
      expect(
        RedactingLogInterceptor.redactBody(form),
        RedactingLogInterceptor.multipartPlaceholder,
      );
    });

    test('no secret reaches the log during a full request', () async {
      final lines = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/'));
      dio.httpClientAdapter = FakeAdapter((o) => FakeResponse(200, {
            'access': 'ACCESS-SECRET',
            'refresh': 'REFRESH-SECRET',
            'user': {'email': 'a@b.co'},
          }));
      dio.interceptors.add(RedactingLogInterceptor(log: lines.add));
      await dio.post<dynamic>(
        'auth/login',
        data: {'email': 'a@b.co', 'password': 'PASSWORD-SECRET'},
        options: Options(headers: {'Authorization': 'Bearer BEARER-SECRET'}),
      );
      final all = lines.join('\n');
      for (final secret in [
        'ACCESS-SECRET',
        'REFRESH-SECRET',
        'PASSWORD-SECRET',
        'BEARER-SECRET',
      ]) {
        expect(all, isNot(contains(secret)), reason: secret);
      }
      expect(all, contains('auth/login'));
    });
  });
}
