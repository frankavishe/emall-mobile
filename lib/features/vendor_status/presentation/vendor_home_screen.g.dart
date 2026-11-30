// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_home_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in vendor's shops, refetched on resume and pull-to-refresh
/// (FR-031).

@ProviderFor(vendorShops)
final vendorShopsProvider = VendorShopsProvider._();

/// The signed-in vendor's shops, refetched on resume and pull-to-refresh
/// (FR-031).

final class VendorShopsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShopSummary>>,
          List<ShopSummary>,
          FutureOr<List<ShopSummary>>
        >
    with
        $FutureModifier<List<ShopSummary>>,
        $FutureProvider<List<ShopSummary>> {
  /// The signed-in vendor's shops, refetched on resume and pull-to-refresh
  /// (FR-031).
  VendorShopsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vendorShopsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vendorShopsHash();

  @$internal
  @override
  $FutureProviderElement<List<ShopSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ShopSummary>> create(Ref ref) {
    return vendorShops(ref);
  }
}

String _$vendorShopsHash() => r'cb637dbcf60a6e31b0deedee4ccebab9a19c1d8e';
