import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card_skeleton.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_grid.dart';

ProductSummary product(int id) => ProductSummary(
      id: id,
      name: 'Product $id',
      priceTzs: 1000 * id,
      inStock: true,
      shopName: 'Shop',
    );

Paged<ProductSummary> page(int count, {int? next, Object? moreError}) => Paged(
      items: List.generate(count, (i) => product(i + 1)),
      nextPage: next,
      total: count,
      moreError: moreError,
    );

/// A scripted [PagedProducts] that counts calls instead of fetching.
class FakePaged extends PagedProducts {
  FakePaged(this.initial);

  final Future<Paged<ProductSummary>> Function() initial;
  int loadMoreCalls = 0;
  int retryCalls = 0;
  int refreshCalls = 0;

  @override
  Future<Paged<ProductSummary>> build(ProductQuery query) => initial();

  @override
  Future<void> loadMore() async => loadMoreCalls++;

  @override
  Future<void> retryMore() async => retryCalls++;

  @override
  Future<void> refresh() async => refreshCalls++;
}

void main() {
  late FakePaged fake;

  Future<void> pumpGrid(
    WidgetTester tester,
    Future<Paged<ProductSummary>> Function() initial, {
    Widget? empty,
  }) async {
    fake = FakePaged(initial);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [pagedProductsProvider.overrideWith2((_) => fake)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ProductGrid(query: const ProductQuery(), empty: empty),
          ),
        ),
      ),
    );
  }

  testWidgets('6 skeleton cards while loading', (tester) async {
    final never = Completer<Paged<ProductSummary>>();
    await pumpGrid(tester, () => never.future);
    await tester.pump();
    expect(find.byType(ProductCardSkeleton), findsNWidgets(6));
  });

  testWidgets('renders products and loads more near the end', (tester) async {
    await pumpGrid(tester, () async => page(20, next: 2));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ProductCard), findsWidgets);
    expect(fake.loadMoreCalls, 0);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2500));
    await tester.pump();
    expect(fake.loadMoreCalls, greaterThan(0));
  });

  testWidgets('the end marker when there is no more', (tester) async {
    await pumpGrid(tester, () async => page(2));
    await tester.pumpAndSettle();
    expect(find.text(ProductGrid.endText), findsOneWidget);
  });

  testWidgets("a load-more error shows Couldn't load more Â· Retry", (
    tester,
  ) async {
    const err = ApiException(kind: ApiErrorKind.server, message: 'x');
    await pumpGrid(tester, () async => page(2, next: 2, moreError: err));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load more"), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Retry'));
    expect(fake.retryCalls, 1);
  });

  testWidgets('pull to refresh calls refresh', (tester) async {
    await pumpGrid(tester, () async => page(4));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(fake.refreshCalls, 1);
  });

  testWidgets('empty items show the empty widget', (tester) async {
    await pumpGrid(
      tester,
      () async => page(0),
      empty: const Text('No products yet. Check back soon.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('No products yet. Check back soon.'), findsOneWidget);
  });

  testWidgets('a first-page error shows the message and Retry', (tester) async {
    await pumpGrid(
      tester,
      () async => throw const ApiException(
        kind: ApiErrorKind.server,
        message: ApiException.genericMessage,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(ApiException.genericMessage), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Retry'), findsOneWidget);
  });

  testWidgets('offline shows the offline message', (tester) async {
    await pumpGrid(
      tester,
      () async => throw const ApiException(
        kind: ApiErrorKind.network,
        message: ApiException.offlineMessage,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(ApiException.offlineMessage), findsOneWidget);
  });
}
