import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_store.dart';

/// The in-memory access token. It is never persisted (data-model AuthSession).
class AccessTokenHolder {
  String? token;

  void clear() => token = null;
}

/// Attaches the bearer token and transparently refreshes it on a 401
/// (research R2).
///
/// - Exactly one `POST auth/refresh` is in flight at a time; concurrent 401s
///   await the same [Completer]. The backend rotates and blacklists refresh
///   tokens, so two parallel refreshes would sign the user out.
/// - The rotated refresh token is stored *before* waiters resume.
/// - The original request is retried once, on [bareDio], so this interceptor
///   never re-enters itself.
/// - When the refresh fails, the session is wiped and [onSessionEnded] fires.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.tokens,
    required this.store,
    required this.bareDio,
    this.onSessionEnded,
  });

  final AccessTokenHolder tokens;
  final TokenStore store;

  /// A Dio without this interceptor, used for the refresh call and retries.
  final Dio bareDio;

  /// Called after a refresh is refused. Wired to the auth controller in T048.
  void Function()? onSessionEnded;

  static const _sentTokenKey = 'mm_sent_access';
  static const _retriedKey = 'mm_auth_retried';

  /// Endpoints whose 401 means "bad credentials", not "access expired".
  /// Bearer endpoints under `auth/` (`auth/me`, `auth/me/avatar`,
  /// `auth/verify-email/request`) still go through the refresh flow.
  static const _noRefreshPaths = {
    'auth/login',
    'auth/register/customer',
    'auth/register/vendor',
    'auth/refresh',
    'auth/logout',
    'auth/verify-email/confirm',
    'auth/password-reset/request',
    'auth/password-reset/confirm',
  };

  Completer<String?>? _inflight;

  static String _normalize(String path) {
    var p = path;
    final i = p.indexOf('/api/');
    if (i >= 0) p = p.substring(i + 5);
    while (p.startsWith('/')) {
      p = p.substring(1);
    }
    final q = p.indexOf('?');
    return q >= 0 ? p.substring(0, q) : p;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokens.token;
    if (token != null && !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_sentTokenKey] = token;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[_retriedKey] == true ||
        _noRefreshPaths.contains(_normalize(options.path))) {
      return handler.next(err);
    }

    // onError calls are queued; if an earlier 401 already refreshed the token,
    // just retry with the new one.
    final sent = options.extra[_sentTokenKey] as String?;
    final current = tokens.token;
    final newToken = (current != null && current != sent)
        ? current
        : await refreshAccessToken();

    if (newToken == null) return handler.next(err);

    try {
      final retry = options.copyWith(
        headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
        extra: {
          ...options.extra,
          _retriedKey: true,
          _sentTokenKey: newToken,
        },
      );
      handler.resolve(await bareDio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Single-flight refresh. Returns the new access token, or null when the
  /// session has ended (the store is then already cleared).
  Future<String?> refreshAccessToken() {
    final existing = _inflight;
    if (existing != null) return existing.future;
    final completer = _inflight = Completer<String?>();
    _doRefresh().then(completer.complete).whenComplete(() => _inflight = null);
    return completer.future;
  }

  Future<String?> _doRefresh() async {
    final refresh = await store.readRefresh();
    if (refresh == null) {
      await _endSession();
      return null;
    }
    try {
      final res = await bareDio.post<Map<String, dynamic>>(
        'auth/refresh',
        data: {'refresh': refresh},
      );
      final access = res.data?['access'] as String?;
      final rotated = res.data?['refresh'] as String?;
      if (access == null) throw StateError('refresh returned no access token');
      if (rotated != null) await store.writeRefresh(rotated);
      tokens.token = access;
      return access;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 400 || status == 403) {
        await _endSession();
      }
      // Network failures keep the session; the caller sees the original 401.
      return null;
    } on StateError {
      await _endSession();
      return null;
    }
  }

  Future<void> _endSession() async {
    tokens.clear();
    await store.clear();
    onSessionEnded?.call();
  }
}
