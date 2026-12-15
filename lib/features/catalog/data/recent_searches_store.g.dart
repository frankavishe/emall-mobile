// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_searches_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The store. Building it registers [RecentSearchesStore.clear] as a
/// sign-out hook, so the list is wiped on sign-out and when the session ends
/// (FR-015). `App` reads it at launch.

@ProviderFor(recentSearchesStore)
final recentSearchesStoreProvider = RecentSearchesStoreProvider._();

/// The store. Building it registers [RecentSearchesStore.clear] as a
/// sign-out hook, so the list is wiped on sign-out and when the session ends
/// (FR-015). `App` reads it at launch.

final class RecentSearchesStoreProvider
    extends
        $FunctionalProvider<
          RecentSearchesStore,
          RecentSearchesStore,
          RecentSearchesStore
        >
    with $Provider<RecentSearchesStore> {
  /// The store. Building it registers [RecentSearchesStore.clear] as a
  /// sign-out hook, so the list is wiped on sign-out and when the session ends
  /// (FR-015). `App` reads it at launch.
  RecentSearchesStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesStoreHash();

  @$internal
  @override
  $ProviderElement<RecentSearchesStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecentSearchesStore create(Ref ref) {
    return recentSearchesStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecentSearchesStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecentSearchesStore>(value),
    );
  }
}

String _$recentSearchesStoreHash() =>
    r'b9cd3dce45c4b4b03edebd7ac4b2374344d585ee';

/// The recent keywords, for the Search screen. Invalidate after a change.

@ProviderFor(recentSearches)
final recentSearchesProvider = RecentSearchesProvider._();

/// The recent keywords, for the Search screen. Invalidate after a change.

final class RecentSearchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// The recent keywords, for the Search screen. Invalidate after a change.
  RecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return recentSearches(ref);
  }
}

String _$recentSearchesHash() => r'a81fcb752011f3297ad3d97f449fa0ff6d2e632c';
