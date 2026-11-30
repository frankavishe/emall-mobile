// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_shops_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(vendorShopsRepository)
final vendorShopsRepositoryProvider = VendorShopsRepositoryProvider._();

final class VendorShopsRepositoryProvider
    extends
        $FunctionalProvider<
          VendorShopsRepository,
          VendorShopsRepository,
          VendorShopsRepository
        >
    with $Provider<VendorShopsRepository> {
  VendorShopsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vendorShopsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vendorShopsRepositoryHash();

  @$internal
  @override
  $ProviderElement<VendorShopsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VendorShopsRepository create(Ref ref) {
    return vendorShopsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VendorShopsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VendorShopsRepository>(value),
    );
  }
}

String _$vendorShopsRepositoryHash() =>
    r'7aec104d202ab090468501aedbc09a1de73172a8';
