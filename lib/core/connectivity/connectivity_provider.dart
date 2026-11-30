import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

/// OS connectivity changes. Overridden in tests.
@Riverpod(keepAlive: true)
Stream<List<ConnectivityResult>> connectivityChanges(Ref ref) =>
    Connectivity().onConnectivityChanged;

/// Whether the app should show the offline banner (research R8).
///
/// `connectivity_plus` alone reports "wifi" even with no internet, so request
/// outcomes also count: a connection error or timeout marks the app offline
/// until the next successful response or a connectivity change.
@Riverpod(keepAlive: true)
class IsOffline extends _$IsOffline {
  @override
  bool build() {
    ref.listen(connectivityChangesProvider, (_, next) {
      final results = next.value;
      if (results == null) return;
      state = results.isEmpty ||
          results.every((r) => r == ConnectivityResult.none);
    });
    return false;
  }

  void markOffline() {
    if (!state) state = true;
  }

  void markOnline() {
    if (state) state = false;
  }
}

/// Feeds request outcomes into [IsOffline].
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({required this.onOffline, required this.onOnline});

  final void Function() onOffline;
  final void Function() onOnline;

  static const _offlineTypes = {
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.sendTimeout,
  };

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    onOnline();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_offlineTypes.contains(err.type)) {
      onOffline();
    } else if (err.response != null) {
      // The server answered, so the network is up.
      onOnline();
    }
    handler.next(err);
  }
}
