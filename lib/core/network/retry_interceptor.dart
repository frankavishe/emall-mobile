import 'package:dio/dio.dart';

/// Retries idempotent requests (GET/HEAD) after a transport failure
/// (Constitution VI). Never retries writes or HTTP error responses.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.delays = const [
      Duration(milliseconds: 500),
      Duration(milliseconds: 1500),
    ],
  });

  final Dio dio;

  /// Backoff before each retry; its length is the maximum number of retries.
  final List<Duration> delays;

  static const _attemptKey = 'mm_retry_attempt';
  static const _idempotent = {'GET', 'HEAD'};
  static const _retryable = {
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.sendTimeout,
  };

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!_idempotent.contains(options.method.toUpperCase()) ||
        !_retryable.contains(err.type) ||
        attempt >= delays.length) {
      return handler.next(err);
    }
    await Future<void>.delayed(delays[attempt]);
    try {
      final retry = options.copyWith(
        extra: {...options.extra, _attemptKey: attempt + 1},
      );
      handler.resolve(await dio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
