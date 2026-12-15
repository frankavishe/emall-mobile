import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/presentation/category_products_screen.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';

import '../../helpers/catalog_fakes.dart';

void main() {
  late List<ProductQuery> queries;

  Future<void> pump(WidgetTester tester, {int count = 3, String? name}) async {
    queries = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pagedProductsProvider.overrideWith2(
            (_) => FakePaged(() async => page(count), queries: queries),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: CategoryProductsScreen(slug: 'fashion', name: name),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('titled with the name; lists the category products',
      (tester) async {
    await pump(tester, name: 'Fashion');
    expect(find.widgetWithText(AppBar, 'Fashion'), findsOneWidget);
    expect(queries, [const ProductQuery(categorySlug: 'fashion')]);
    expect(find.byType(ProductCard), findsNWidgets(3));
  });

  testWidgets('falls back to the slug without a name', (tester) async {
    await pump(tester);
    expect(find.widgetWithText(AppBar, 'fashion'), findsOneWidget);
  });

  testWidgets('the empty state', (tester) async {
    await pump(tester, count: 0, name: 'Fashion');
    expect(find.text(CategoryProductsScreen.emptyText), findsOneWidget);
  });
}
