import 'package:dio/dio.dart';

enum ApiErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  validation,
  throttled,
  server,
  unknown,
}

/// A user-presentable API failure (research R12).
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  static const genericMessage = 'Something went wrong.';
  static const throttledMessage =
      'Too many attempts, please wait and try again.';
  static const offlineMessage =
      "You're offline. Check your connection and try again.";
  static const timeoutMessage = 'The request timed out. Please try again.';

  final ApiErrorKind kind;
  final int? statusCode;
  final String message;

  /// DRF field errors, e.g. `{"email": ["Enter a valid email address."]}`.
  final Map<String, List<String>> fieldErrors;

  /// First error for [field], for an input's `errorText`.
  String? fieldError(String field) {
    final list = fieldErrors[field];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  bool get isOffline =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: offlineMessage,
        );
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          kind: ApiErrorKind.timeout,
          message: timeoutMessage,
        );
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      default:
        if (e.error is ApiException) return e.error! as ApiException;
        return ApiException(
          kind: ApiErrorKind.unknown,
          statusCode: e.response?.statusCode,
          message: genericMessage,
        );
    }
  }

  /// Wraps any error into an [ApiException].
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) return ApiException.fromDio(error);
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: genericMessage,
    );
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final data = response?.data;

    String? detail;
    final fields = <String, List<String>>{};
    if (data is Map) {
      for (final entry in data.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (key == 'detail' || key == 'non_field_errors') {
          final text = _asMessages(value).join(' ');
          if (text.isNotEmpty) detail ??= text;
        } else {
          final msgs = _asMessages(value);
          if (msgs.isNotEmpty) fields[key] = msgs;
        }
      }
    }

    if (status == 429) {
      return ApiException(
        kind: ApiErrorKind.throttled,
        statusCode: status,
        message: throttledMessage,
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        kind: ApiErrorKind.server,
        statusCode: status,
        message: genericMessage,
      );
    }
    final kind = switch (status) {
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      400 || 422 => ApiErrorKind.validation,
      _ => ApiErrorKind.unknown,
    };
    return ApiException(
      kind: kind,
      statusCode: status,
      message: detail ??
          (fields.isNotEmpty ? fields.values.first.first : genericMessage),
      fieldErrors: fields,
    );
  }

  static List<String> _asMessages(Object? value) {
    if (value is String) return [value];
    if (value is List) {
      return value.map((v) => v.toString()).where((s) => s.isNotEmpty).toList();
    }
    return const [];
  }

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}
