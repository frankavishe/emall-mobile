import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Dev-only request/response logger that never prints secrets (research R9,
/// SC-006). Added to the client only when `Env.dev`.
class RedactingLogInterceptor extends Interceptor {
  RedactingLogInterceptor({void Function(String line)? log})
      : _log = log ?? ((line) => debugPrint(line));

  static const mask = '***';
  static const multipartPlaceholder = '<multipart body omitted>';

  static const sensitiveHeaders = {'authorization', 'cookie', 'set-cookie'};
  static const sensitiveKeys = {
    'password',
    'new_password',
    'code',
    'refresh',
    'access',
    'phone',
    'msisdn',
  };

  final void Function(String line) _log;

  /// Returns a copy of [headers] with credential headers masked.
  static Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) => {
        for (final e in headers.entries)
          e.key: sensitiveHeaders.contains(e.key.toLowerCase()) ? mask : e.value,
      };

  /// Returns a log-safe copy of a request/response [body]: sensitive JSON
  /// keys are masked at any depth and multipart bodies are never included.
  static Object? redactBody(Object? body) {
    if (body is FormData) return multipartPlaceholder;
    if (body is String) {
      final trimmed = body.trimLeft();
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          return jsonEncode(redactBody(jsonDecode(body)));
        } on FormatException {
          return body;
        }
      }
      return body;
    }
    if (body is Map) {
      return {
        for (final e in body.entries)
          e.key: sensitiveKeys.contains(e.key.toString().toLowerCase())
              ? mask
              : redactBody(e.value),
      };
    }
    if (body is List) return body.map(redactBody).toList();
    return body;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log('--> ${options.method} ${options.uri}');
    _log('    headers: ${redactHeaders(options.headers)}');
    if (options.data != null) _log('    body: ${redactBody(options.data)}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    _log('<-- ${response.statusCode} ${o.method} ${o.uri}');
    if (response.data != null) _log('    body: ${redactBody(response.data)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    _log('<-- ERROR ${err.response?.statusCode ?? err.type.name} '
        '${o.method} ${o.uri}');
    final data = err.response?.data;
    if (data != null) _log('    body: ${redactBody(data)}');
    handler.next(err);
  }
}
