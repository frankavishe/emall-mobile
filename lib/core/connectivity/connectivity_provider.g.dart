// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// OS connectivity changes. Overridden in tests.

@ProviderFor(connectivityChanges)
final connectivityChangesProvider = ConnectivityChangesProvider._();

/// OS connectivity changes. Overridden in tests.

final class ConnectivityChangesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConnectivityResult>>,
          List<ConnectivityResult>,
          Stream<List<ConnectivityResult>>
        >
    with
        $FutureModifier<List<ConnectivityResult>>,
        $StreamProvider<List<ConnectivityResult>> {
  /// OS connectivity changes. Overridden in tests.
  ConnectivityChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityChangesHash();

  @$internal
  @override
  $StreamProviderElement<List<ConnectivityResult>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ConnectivityResult>> create(Ref ref) {
    return connectivityChanges(ref);
  }
}

String _$connectivityChangesHash() =>
    r'b9cdca0d9d2736e812c2ebf9ca37986ffe9b8d75';

/// Whether the app should show the offline banner (research R8).
///
/// `connectivity_plus` alone reports "wifi" even with no internet, so request
/// outcomes also count: a connection error or timeout marks the app offline
/// until the next successful response or a connectivity change.

@ProviderFor(IsOffline)
final isOfflineProvider = IsOfflineProvider._();

/// Whether the app should show the offline banner (research R8).
///
/// `connectivity_plus` alone reports "wifi" even with no internet, so request
/// outcomes also count: a connection error or timeout marks the app offline
/// until the next successful response or a connectivity change.
final class IsOfflineProvider extends $NotifierProvider<IsOffline, bool> {
  /// Whether the app should show the offline banner (research R8).
  ///
  /// `connectivity_plus` alone reports "wifi" even with no internet, so request
  /// outcomes also count: a connection error or timeout marks the app offline
  /// until the next successful response or a connectivity change.
  IsOfflineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOfflineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOfflineHash();

  @$internal
  @override
  IsOffline create() => IsOffline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isOfflineHash() => r'68b75589be8707c1b2b2860a9acd8e1cb833a8ba';

/// Whether the app should show the offline banner (research R8).
///
/// `connectivity_plus` alone reports "wifi" even with no internet, so request
/// outcomes also count: a connection error or timeout marks the app offline
/// until the next successful response or a connectivity change.

abstract class _$IsOffline extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
