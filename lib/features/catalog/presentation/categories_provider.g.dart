// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The product category tree, alphabetical as the server sends it. Used by
/// the Home chips, the filter sheet and the Categories tab.

@ProviderFor(categories)
final categoriesProvider = CategoriesProvider._();

/// The product category tree, alphabetical as the server sends it. Used by
/// the Home chips, the filter sheet and the Categories tab.

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          FutureOr<List<Category>>
        >
    with $FutureModifier<List<Category>>, $FutureProvider<List<Category>> {
  /// The product category tree, alphabetical as the server sends it. Used by
  /// the Home chips, the filter sheet and the Categories tab.
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'categoriesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Category>> create(Ref ref) {
    return categories(ref);
  }
}

String _$categoriesHash() => r'ee1cdbd8d4f2fab7eb94f0e9fcdc55afaa92cb81';
