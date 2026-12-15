import 'package:flutter/material.dart';

import '../domain/product_query.dart';
import 'widgets/product_grid.dart';

/// The products in one category (US1 chips, US4 Categories tab).
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({super.key, required this.slug, this.name});

  final String slug;

  /// The display name, passed as `?name=`; the slug is shown without it.
  final String? name;

  static const emptyText = 'No products in this category yet.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name ?? slug)),
      body: ProductGrid(
        query: ProductQuery(categorySlug: slug),
        empty: const GridMessage(text: emptyText),
      ),
    );
  }
}
