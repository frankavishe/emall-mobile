// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The in-memory access token, shared by the interceptor and the repository.

@ProviderFor(accessTokenHolder)
final accessTokenHolderProvider = AccessTokenHolderProvider._();

/// The in-memory access token, shared by the interceptor and the repository.

final class AccessTokenHolderProvider
    extends
        $FunctionalProvider<
          AccessTokenHolder,
          AccessTokenHolder,
          AccessTokenHolder
        >
    with $Provider<AccessTokenHolder> {
  /// The in-memory access token, shared by the interceptor and the repository.
  AccessTokenHolderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accessTokenHolderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accessTokenHolderHash();

  @$internal
  @override
  $ProviderElement<AccessTokenHolder> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AccessTokenHolder create(Ref ref) {
    return accessTokenHolder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccessTokenHolder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccessTokenHolder>(value),
    );
  }
}

String _$accessTokenHolderHash() => r'7a899a8bacf1f8b46ebd99e98f992f85e89bdd27';

/// A Dio with no auth handling, used for `auth/refresh` and auth retries.

@ProviderFor(bareDio)
final bareDioProvider = BareDioProvider._();

/// A Dio with no auth handling, used for `auth/refresh` and auth retries.

final class BareDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// A Dio with no auth handling, used for `auth/refresh` and auth retries.
  BareDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bareDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bareDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return bareDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$bareDioHash() => r'eaee792b3eaeaba5f08c24dc40fb8b33dfaf23bb';

@ProviderFor(authInterceptor)
final authInterceptorProvider = AuthInterceptorProvider._();

final class AuthInterceptorProvider
    extends
        $FunctionalProvider<AuthInterceptor, AuthInterceptor, AuthInterceptor>
    with $Provider<AuthInterceptor> {
  AuthInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authInterceptorHash();

  @$internal
  @override
  $ProviderElement<AuthInterceptor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthInterceptor create(Ref ref) {
    return authInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthInterceptor>(value),
    );
  }
}

String _$authInterceptorHash() => r'9312093550769d6b60f79dc3cff4ac3ffda4bc9f';

/// The app's API client (Constitution VI): mobile-mode headers, 15 s
/// timeouts and the interceptors Retry -> Auth -> Connectivity -> (dev) Log.

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

/// The app's API client (Constitution VI): mobile-mode headers, 15 s
/// timeouts and the interceptors Retry -> Auth -> Connectivity -> (dev) Log.

final class ApiClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The app's API client (Constitution VI): mobile-mode headers, 15 s
  /// timeouts and the interceptors Retry -> Auth -> Connectivity -> (dev) Log.
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$apiClientHash() => r'6ec987fab9dfc9d198bbb08485c52c991cb4ea35';

/// The client for the public catalog (002 research R1): the same options and
/// interceptors as [apiClient] but **no** auth interceptor. It never sends a
/// token, so an expired session can't fail or end a browse; a 401 is just an
/// error. Retry -> Connectivity -> (dev) Log.

@ProviderFor(publicApiClient)
final publicApiClientProvider = PublicApiClientProvider._();

/// The client for the public catalog (002 research R1): the same options and
/// interceptors as [apiClient] but **no** auth interceptor. It never sends a
/// token, so an expired session can't fail or end a browse; a 401 is just an
/// error. Retry -> Connectivity -> (dev) Log.

final class PublicApiClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The client for the public catalog (002 research R1): the same options and
  /// interceptors as [apiClient] but **no** auth interceptor. It never sends a
  /// token, so an expired session can't fail or end a browse; a 401 is just an
  /// error. Retry -> Connectivity -> (dev) Log.
  PublicApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publicApiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publicApiClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return publicApiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$publicApiClientHash() => r'f944d36b4f66b82177c82ea4a32959dcb13a6451';
