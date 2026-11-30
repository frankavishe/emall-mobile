import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';

DioException _bad(int status, Object? data) {
  final req = RequestOptions(path: 'x');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: status, data: data),
  );
}

void main() {
  group('ApiException.fromDio (R12)', () {
    test('detail becomes the message', () {
      final e = ApiException.fromDio(
        _bad(401, {'detail': 'Invalid email or password.'}),
      );
      expect(e.kind, ApiErrorKind.unauthorized);
      expect(e.statusCode, 401);
      expect(e.message, 'Invalid email or password.');
    });

    test('field lists become fieldErrors', () {
      final e = ApiException.fromDio(_bad(400, {
        'email': ['A user with this email already exists.'],
        'password': ['This password is too short.', 'Too common.'],
      }));
      expect(e.kind, ApiErrorKind.validation);
      expect(e.fieldErrors['password'], hasLength(2));
      expect(e.fieldError('email'), 'A user with this email already exists.');
    });

    test('403 maps to forbidden and keeps detail', () {
      final e = ApiException.fromDio(
        _bad(403, {'detail': 'This account has been blocked.'}),
      );
      expect(e.kind, ApiErrorKind.forbidden);
      expect(e.message, 'This account has been blocked.');
    });

    test('429 maps to throttled with the friendly message', () {
      final e = ApiException.fromDio(
        _bad(429, {'detail': 'Request was throttled.'}),
      );
      expect(e.kind, ApiErrorKind.throttled);
      expect(e.message, 'Too many attempts, please wait and try again.');
    });

    test('5xx maps to "Something went wrong."', () {
      for (final status in [500, 502, 503]) {
        final e = ApiException.fromDio(_bad(status, '<html>oops</html>'));
        expect(e.kind, ApiErrorKind.server);
        expect(e.message, 'Something went wrong.');
      }
    });

    test('connectionError maps to network', () {
      final e = ApiException.fromDio(DioException(
        requestOptions: RequestOptions(path: 'x'),
        type: DioExceptionType.connectionError,
      ));
      expect(e.kind, ApiErrorKind.network);
      expect(e.isOffline, isTrue);
    });

    test('timeouts map to timeout (treated as offline)', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      ]) {
        final e = ApiException.fromDio(
          DioException(requestOptions: RequestOptions(path: 'x'), type: type),
        );
        expect(e.kind, ApiErrorKind.timeout);
        expect(e.isOffline, isTrue);
      }
    });
  });
}
