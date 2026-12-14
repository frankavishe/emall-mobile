// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_products_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One paged product listing per [ProductQuery] (research R3,
/// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
/// for an older search can never overwrite a newer one.

@ProviderFor(PagedProducts)
final pagedProductsProvider = PagedProductsFamily._();

/// One paged product listing per [ProductQuery] (research R3,
/// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
/// for an older search can never overwrite a newer one.
final class PagedProductsProvider
    extends $AsyncNotifierProvider<PagedProducts, Paged<ProductSummary>> {
  /// One paged product listing per [ProductQuery] (research R3,
  /// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
  /// for an older search can never overwrite a newer one.
  PagedProductsProvider._({
    required PagedProductsFamily super.from,
    required ProductQuery super.argument,
  }) : super(
         retry: noRetry,
         name: r'pagedProductsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pagedProductsHash();

  @override
  String toString() {
    return r'pagedProductsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PagedProducts create() => PagedProducts();

  @override
  bool operator ==(Object other) {
    return other is PagedProductsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pagedProductsHash() => r'54c6f3079b3ccfe0f083a7156cf88f90d10174a5';

/// One paged product listing per [ProductQuery] (research R3,
/// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
/// for an older search can never overwrite a newer one.

final class PagedProductsFamily extends $Family
    with
        $ClassFamilyOverride<
          PagedProducts,
          AsyncValue<Paged<ProductSummary>>,
          Paged<ProductSummary>,
          FutureOr<Paged<ProductSummary>>,
          ProductQuery
        > {
  PagedProductsFamily._()
    : super(
        retry: noRetry,
        name: r'pagedProductsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One paged product listing per [ProductQuery] (research R3,
  /// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
  /// for an older search can never overwrite a newer one.

  PagedProductsProvider call(ProductQuery query) =>
      PagedProductsProvider._(argument: query, from: this);

  @override
  String toString() => r'pagedProductsProvider';
}

/// One paged product listing per [ProductQuery] (research R3,
/// data-model.md "Paged`<T>`"). Equal queries share state, so a late reply
/// for an older search can never overwrite a newer one.

abstract class _$PagedProducts extends $AsyncNotifier<Paged<ProductSummary>> {
  late final _$args = ref.$arg as ProductQuery;
  ProductQuery get query => _$args;

  FutureOr<Paged<ProductSummary>> build(ProductQuery query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<Paged<ProductSummary>>, Paged<ProductSummary>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Paged<ProductSummary>>,
                Paged<ProductSummary>
              >,
              AsyncValue<Paged<ProductSummary>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
