import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/catalog/domain/category.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/categories_provider.dart';
import 'package:mangimall_mobile/features/catalog/presentation/filter_sheet.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/search_controller.dart';
import 'package:mangimall_mobile/features/catalog/presentation/search_screen.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/catalog_fakes.dart';

const _categories = [
  Category(
    slug: 'electronics',
    name: 'Electronics',
    children: [
      Category(slug: 'phones', name: 'Phones'),
      Category(slug: 'cables', name: 'Cables'),
    ],
  ),
  Category(slug: 'fashion', name: 'Fashion'),
];

void main() {
  late List<ProductQuery> queries;

  Future<void> pump(
    WidgetTester tester, {
    List<String> recent = const [],
    String? initialCategory,
    Paged<ProductSummary> Function(ProductQuery q)? results,
  }) async {
    tester.view.physicalSize = const Size(1260, 2700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'catalog.recent_searches': recent,
    });
    queries = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((_) async => _categories),
          pagedProductsProvider.overrideWith2((q) {
            final r = results ?? (_) => page(3);
            return FakePaged(() async => r(q), queries: queries);
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: SearchScreen(initialCategory: initialCategory),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).first, text);
    await tester.pump(ProductSearch.debounce);
    await tester.pumpAndSettle();
  }

  group('recent searches', () {
    testWidgets('show newest first, each removable, with Clear',
        (tester) async {
      await pump(tester, recent: ['cable', 'phone', 'dress']);
      final tiles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(tiles, ['cable', 'phone', 'dress']);
      expect(find.byTooltip('Remove phone'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove phone'));
      await tester.pumpAndSettle();
      expect(find.text('phone'), findsNothing);
      expect(find.text('cable'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('catalog.recent_searches'), isNull);
    });

    testWidgets('tapping one searches for it', (tester) async {
      await pump(tester, recent: ['cable']);
      await tester.tap(find.text('cable'));
      await tester.pumpAndSettle();
      expect(queries, [const ProductQuery(q: 'cable')]);
      expect(find.byType(ProductCard), findsNWidgets(3));
    });
  });

  testWidgets('typing searches after the pause and shows results',
      (tester) async {
    await pump(tester);
    await type(tester, 'cable');
    expect(queries, [const ProductQuery(q: 'cable')]);
    expect(find.byType(ProductCard), findsNWidgets(3));
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNothing);
  });

  testWidgets('no results: the keyword and a hint', (tester) async {
    await pump(tester, results: (_) => page(0));
    await type(tester, 'zzzz');
    expect(find.text('No products match "zzzz"'), findsOneWidget);
    expect(find.text(SearchScreen.noMatchHint), findsOneWidget);
  });

  group('filter sheet', () {
    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Filters'));
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    FilledButton apply(WidgetTester tester) =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Apply'));

    testWidgets('shows the category tree and price fields', (tester) async {
      await pump(tester);
      await open(tester);
      expect(find.text('All categories'), findsOneWidget);
      expect(find.text('Electronics'), findsOneWidget);
      expect(find.text('Fashion'), findsOneWidget);
      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();
      expect(find.text('Phones'), findsOneWidget);
      expect(find.text('All Electronics'), findsOneWidget);
      expect(field('Minimum'), findsOneWidget);
      expect(field('Maximum'), findsOneWidget);
    });

    testWidgets('the keyboard stays closed after the sheet closes',
        (tester) async {
      await pump(tester);
      await type(tester, 'cable');
      final box = tester.widget<EditableText>(find.byType(EditableText).first);
      expect(box.focusNode.hasFocus, isTrue);
      await open(tester);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(box.focusNode.hasFocus, isFalse);
    });

    testWidgets('min above max is explained and cannot be applied',
        (tester) async {
      await pump(tester);
      await open(tester);
      await tester.enterText(field('Minimum'), '20000');
      await tester.enterText(field('Maximum'), '5000');
      await tester.pump();
      expect(find.text(FilterSheet.minAboveMaxText), findsOneWidget);
      expect(apply(tester).onPressed, isNull);
    });

    testWidgets('a negative price is explained and cannot be applied',
        (tester) async {
      await pump(tester);
      await open(tester);
      await tester.enterText(field('Minimum'), '-5');
      await tester.pump();
      expect(find.text(FilterSheet.negativeText), findsOneWidget);
      expect(apply(tester).onPressed, isNull);
    });

    testWidgets('applied filters show as chips with delete and Clear all',
        (tester) async {
      await pump(tester);
      await type(tester, 'cable');
      await open(tester);
      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Phones'));
      await tester.enterText(field('Minimum'), '5000');
      await tester.enterText(field('Maximum'), '20000');
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(
        queries.last,
        const ProductQuery(
          q: 'cable',
          categorySlug: 'phones',
          minPrice: 5000,
          maxPrice: 20000,
        ),
      );
      expect(find.widgetWithText(InputChip, 'Phones'), findsOneWidget);
      expect(
        find.widgetWithText(InputChip, 'TZS 5,000 – TZS 20,000'),
        findsOneWidget,
      );
      expect(find.text('Clear all'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove price filter'));
      await tester.pumpAndSettle();
      expect(
        queries.last,
        const ProductQuery(q: 'cable', categorySlug: 'phones'),
      );
      expect(find.byType(InputChip), findsOneWidget);

      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(queries.last, const ProductQuery(q: 'cable'));
      expect(find.byType(InputChip), findsNothing);
      expect(find.byType(ProductCard), findsNWidgets(3));
    });
  });

  testWidgets('opened with ?category=phones it starts with that chip',
      (tester) async {
    await pump(tester, initialCategory: 'phones', recent: ['cable']);
    expect(find.widgetWithText(InputChip, 'Phones'), findsOneWidget);
    expect(queries, [const ProductQuery(categorySlug: 'phones')]);
    expect(find.byType(ProductCard), findsNWidgets(3));
    expect(find.text('cable'), findsNothing);
  });
}
