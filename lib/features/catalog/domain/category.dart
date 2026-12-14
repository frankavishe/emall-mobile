import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

/// A product category from `GET catalog/categories` (data-model.md). Top
/// level categories carry their children (one level only), alphabetical.
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String slug,
    required String name,
    @Default(<Category>[]) List<Category> children,
  }) = _Category;
}

/// The category embedded in a product detail; [parentSlug] is null for a
/// top-level category.
@freezed
abstract class CategoryRef with _$CategoryRef {
  const factory CategoryRef({
    required String slug,
    required String name,
    String? parentSlug,
  }) = _CategoryRef;
}
