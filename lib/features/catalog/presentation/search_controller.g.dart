// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search with a 400 ms debounce, filters and recent searches (FR-012 to
/// FR-015). Named `ProductSearch` because Flutter already has a
/// `SearchController`.
///
/// Each query is its own `pagedProductsProvider` entry. Moving to a new
/// query drops this controller's hold on the old one, which disposes it and
/// cancels its request, so an older keyword's late reply is never shown.

@ProviderFor(ProductSearch)
final productSearchProvider = ProductSearchFamily._();

/// Search with a 400 ms debounce, filters and recent searches (FR-012 to
/// FR-015). Named `ProductSearch` because Flutter already has a
/// `SearchController`.
///
/// Each query is its own `pagedProductsProvider` entry. Moving to a new
/// query drops this controller's hold on the old one, which disposes it and
/// cancels its request, so an older keyword's late reply is never shown.
final class ProductSearchProvider
    extends $NotifierProvider<ProductSearch, SearchState> {
  /// Search with a 400 ms debounce, filters and recent searches (FR-012 to
  /// FR-015). Named `ProductSearch` because Flutter already has a
  /// `SearchController`.
  ///
  /// Each query is its own `pagedProductsProvider` entry. Moving to a new
  /// query drops this controller's hold on the old one, which disposes it and
  /// cancels its request, so an older keyword's late reply is never shown.
  ProductSearchProvider._({
    required ProductSearchFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'productSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productSearchHash();

  @override
  String toString() {
    return r'productSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProductSearch create() => ProductSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProductSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productSearchHash() => r'21651489d11bfd10a319790c62808bd3df9a7a5f';

/// Search with a 400 ms debounce, filters and recent searches (FR-012 to
/// FR-015). Named `ProductSearch` because Flutter already has a
/// `SearchController`.
///
/// Each query is its own `pagedProductsProvider` entry. Moving to a new
/// query drops this controller's hold on the old one, which disposes it and
/// cancels its request, so an older keyword's late reply is never shown.

final class ProductSearchFamily extends $Family
    with
        $ClassFamilyOverride<
          ProductSearch,
          SearchState,
          SearchState,
          SearchState,
          String?
        > {
  ProductSearchFamily._()
    : super(
        retry: null,
        name: r'productSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Search with a 400 ms debounce, filters and recent searches (FR-012 to
  /// FR-015). Named `ProductSearch` because Flutter already has a
  /// `SearchController`.
  ///
  /// Each query is its own `pagedProductsProvider` entry. Moving to a new
  /// query drops this controller's hold on the old one, which disposes it and
  /// cancels its request, so an older keyword's late reply is never shown.

  ProductSearchProvider call(String? initialCategory) =>
      ProductSearchProvider._(argument: initialCategory, from: this);

  @override
  String toString() => r'productSearchProvider';
}

/// Search with a 400 ms debounce, filters and recent searches (FR-012 to
/// FR-015). Named `ProductSearch` because Flutter already has a
/// `SearchController`.
///
/// Each query is its own `pagedProductsProvider` entry. Moving to a new
/// query drops this controller's hold on the old one, which disposes it and
/// cancels its request, so an older keyword's late reply is never shown.

abstract class _$ProductSearch extends $Notifier<SearchState> {
  late final _$args = ref.$arg as String?;
  String? get initialCategory => _$args;

  SearchState build(String? initialCategory);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchState, SearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchState, SearchState>,
              SearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
