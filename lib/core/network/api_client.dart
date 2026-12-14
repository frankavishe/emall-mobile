import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../app/env.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../connectivity/connectivity_provider.dart';
import '../storage/token_store.dart';
import 'auth_interceptor.dart';
import 'redacting_log_interceptor.dart';
import 'retry_interceptor.dart';

part 'api_client.g.dart';

const _timeout = Duration(seconds: 15);

BaseOptions apiBaseOptions() => BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      headers: {'X-Client': 'mobile', 'Accept': 'application/json'},
    );

/// The in-memory access token, shared by the interceptor and the repository.
@Riverpod(keepAlive: true)
AccessTokenHolder accessTokenHolder(Ref ref) => AccessTokenHolder();

/// A Dio with no auth handling, used for `auth/refresh` and auth retries.
@Riverpod(keepAlive: true)
Dio bareDio(Ref ref) {
  final dio = Dio(apiBaseOptions());
  if (Env.isDev) dio.interceptors.add(RedactingLogInterceptor());
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
AuthInterceptor authInterceptor(Ref ref) => AuthInterceptor(
      tokens: ref.watch(accessTokenHolderProvider),
      store: ref.watch(tokenStoreProvider),
      bareDio: ref.watch(bareDioProvider),
      // Read lazily: watching the controller here would create a cycle
      // (controller -> repository -> api -> apiClient -> this interceptor).
      onSessionEnded: () =>
          ref.read(authControllerProvider.notifier).sessionEnded(),
    );

/// The app's API client (Constitution VI): mobile-mode headers, 15 s
/// timeouts and the interceptors Retry -> Auth -> Connectivity -> (dev) Log.
@Riverpod(keepAlive: true)
Dio apiClient(Ref ref) {
  final dio = Dio(apiBaseOptions());
  final offline = ref.read(isOfflineProvider.notifier);
  dio.interceptors.addAll([
    RetryInterceptor(dio: dio),
    ref.watch(authInterceptorProvider),
    ConnectivityInterceptor(
      onOffline: offline.markOffline,
      onOnline: offline.markOnline,
    ),
    if (Env.isDev) RedactingLogInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return dio;
}

/// The client for the public catalog (002 research R1): the same options and
/// interceptors as [apiClient] but **no** auth interceptor. It never sends a
/// token, so an expired session can't fail or end a browse; a 401 is just an
/// error. Retry -> Connectivity -> (dev) Log.
@Riverpod(keepAlive: true)
Dio publicApiClient(Ref ref) {
  final dio = Dio(apiBaseOptions());
  final offline = ref.read(isOfflineProvider.notifier);
  dio.interceptors.addAll([
    RetryInterceptor(dio: dio),
    ConnectivityInterceptor(
      onOffline: offline.markOffline,
      onOnline: offline.markOnline,
    ),
    if (Env.isDev) RedactingLogInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return dio;
}
