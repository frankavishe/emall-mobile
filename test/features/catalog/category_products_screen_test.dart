import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/presentation/category_products_screen.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';

import '../../helpers/catalog_fakes.dart';

void main() {
  late List<ProductQuery> queries;
  late List<String> visited;

  Future<void> pump(WidgetTester tester, {int count = 3, String? name}) async {
    queries = [];
    visited = [];
    final router = GoRouter(
      initialLocation: '/categories/fashion',
      routes: [
        GoRoute(
          path: '/categories/:slug',
          builder: (_, state) => CategoryProductsScreen(
            slug: state.pathParameters['slug']!,
            name: name,
          ),
        ),
        GoRoute(
          path: '/search',
          builder: (_, state) {
            visited.add(state.uri.toString());
            return const Text('SEARCH PAGE');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pagedProductsProvider.overrideWith2(
            (_) => FakePaged(() async => page(count), queries: queries),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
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

  testWidgets('the search action opens search in this category',
      (tester) async {
    await pump(tester, name: 'Fashion');
    await tester.tap(find.byTooltip('Search in this category'));
    await tester.pumpAndSettle();
    expect(visited, ['/search?category=fashion']);
    expect(find.text('SEARCH PAGE'), findsOneWidget);
  });
}
