// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One product page. Throws `CatalogNotFound` when the product is gone or
/// unpublished (FR-011). Disposed when the page closes, so reopening it
/// fetches fresh data.

@ProviderFor(productDetail)
final productDetailProvider = ProductDetailFamily._();

/// One product page. Throws `CatalogNotFound` when the product is gone or
/// unpublished (FR-011). Disposed when the page closes, so reopening it
/// fetches fresh data.

final class ProductDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProductDetail>,
          ProductDetail,
          FutureOr<ProductDetail>
        >
    with $FutureModifier<ProductDetail>, $FutureProvider<ProductDetail> {
  /// One product page. Throws `CatalogNotFound` when the product is gone or
  /// unpublished (FR-011). Disposed when the page closes, so reopening it
  /// fetches fresh data.
  ProductDetailProvider._({
    required ProductDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: noRetry,
         name: r'productDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productDetailHash();

  @override
  String toString() {
    return r'productDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProductDetail> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProductDetail> create(Ref ref) {
    final argument = this.argument as int;
    return productDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productDetailHash() => r'6f1cb7ba8fb180e6090b9fca03551a76fd2d4718';

/// One product page. Throws `CatalogNotFound` when the product is gone or
/// unpublished (FR-011). Disposed when the page closes, so reopening it
/// fetches fresh data.

final class ProductDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProductDetail>, int> {
  ProductDetailFamily._()
    : super(
        retry: noRetry,
        name: r'productDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One product page. Throws `CatalogNotFound` when the product is gone or
  /// unpublished (FR-011). Disposed when the page closes, so reopening it
  /// fetches fresh data.

  ProductDetailProvider call(int id) =>
      ProductDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'productDetailProvider';
}

/// The related products shown under a product (FR-009). The page hides the
/// row when this fails or is empty.

@ProviderFor(relatedProducts)
final relatedProductsProvider = RelatedProductsFamily._();

/// The related products shown under a product (FR-009). The page hides the
/// row when this fails or is empty.

final class RelatedProductsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProductSummary>>,
          List<ProductSummary>,
          FutureOr<List<ProductSummary>>
        >
    with
        $FutureModifier<List<ProductSummary>>,
        $FutureProvider<List<ProductSummary>> {
  /// The related products shown under a product (FR-009). The page hides the
  /// row when this fails or is empty.
  RelatedProductsProvider._({
    required RelatedProductsFamily super.from,
    required int super.argument,
  }) : super(
         retry: noRetry,
         name: r'relatedProductsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$relatedProductsHash();

  @override
  String toString() {
    return r'relatedProductsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ProductSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ProductSummary>> create(Ref ref) {
    final argument = this.argument as int;
    return relatedProducts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RelatedProductsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$relatedProductsHash() => r'bb2e8c0de85d1170d45347a523221e0d45e6a7f9';

/// The related products shown under a product (FR-009). The page hides the
/// row when this fails or is empty.

final class RelatedProductsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ProductSummary>>, int> {
  RelatedProductsFamily._()
    : super(
        retry: noRetry,
        name: r'relatedProductsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The related products shown under a product (FR-009). The page hides the
  /// row when this fails or is empty.

  RelatedProductsProvider call(int id) =>
      RelatedProductsProvider._(argument: id, from: this);

  @override
  String toString() => r'relatedProductsProvider';
}
