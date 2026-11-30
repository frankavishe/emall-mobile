import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// What a [FakeAdapter] handler returns: an HTTP reply, or a transport error.
class FakeResponse {
  FakeResponse(this.status, [this.body]) : errorType = null;
  FakeResponse.error(DioExceptionType this.errorType)
      : status = 0,
        body = null;

  final int status;
  final Object? body;
  final DioExceptionType? errorType;
}

/// A scriptable [HttpClientAdapter] that records every request it receives.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final FutureOr<FakeResponse> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  int count(String method, String path) => requests
      .where((r) => r.method == method && r.path == path)
      .length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final r = await handler(options);
    if (r.errorType != null) {
      throw DioException(requestOptions: options, type: r.errorType!);
    }
    return ResponseBody.fromString(
      r.body == null ? '' : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

