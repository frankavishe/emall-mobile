import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/catalog/data/catalog_repository.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements CatalogRepository {}

ProductSummary product(int id) => ProductSummary(
      id: id,
      name: 'P$id',
      priceTzs: 1000,
      inStock: true,
      shopName: 'Shop',
    );

Paged<ProductSummary> page(List<int> ids, {int? next, int total = 40}) =>
    Paged(items: ids.map(product).toList(), nextPage: next, total: total);

const _err = ApiException(kind: ApiErrorKind.server, message: 'boom');

void main() {
  late _MockRepo repo;
  late ProviderContainer container;
  const query = ProductQuery();

  setUpAll(() => registerFallbackValue(const ProductQuery()));

  setUp(() {
    repo = _MockRepo();
    container = ProviderContainer(
      overrides: [catalogRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  void stubPage(
    int n,
    Future<Paged<ProductSummary>> Function() answer, {
    ProductQuery q = query,
  }) {
    when(
      () => repo.products(
        q,
        page: n,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) => answer());
  }

  Future<Paged<ProductSummary>> load([ProductQuery q = query]) {
    container.listen(pagedProductsProvider(q), (_, _) {});
    return container.read(pagedProductsProvider(q).future);
  }

  PagedProducts notifier([ProductQuery q = query]) =>
      container.read(pagedProductsProvider(q).notifier);

  Paged<ProductSummary> value([ProductQuery q = query]) =>
      container.read(pagedProductsProvider(q)).value!;

  test('loads the first page', () async {
    stubPage(1, () async => page([1, 2], next: 2));
    final first = await load();
    expect(first.items.map((p) => p.id), [1, 2]);
    expect(first.hasMore, isTrue);
  });

  test('loadMore appends page 2 and drops ids already shown', () async {
    stubPage(1, () async => page([1, 2], next: 2));
    stubPage(2, () async => page([2, 3]));
    await load();
    await notifier().loadMore();
    expect(value().items.map((p) => p.id), [1, 2, 3]);
    expect(value().hasMore, isFalse);
  });

  test('a second loadMore while one is in flight is ignored', () async {
    final gate = Completer<Paged<ProductSummary>>();
    stubPage(1, () async => page([1], next: 2));
    stubPage(2, () => gate.future);
    await load();
    final a = notifier().loadMore();
    final b = notifier().loadMore();
    expect(value().loadingMore, isTrue);
    gate.complete(page([2]));
    await Future.wait([a, b]);
    verify(
      () =>
          repo.products(query, page: 2, cancelToken: any(named: 'cancelToken')),
    ).called(1);
  });

  test('loadMore is a no-op at the end of the list', () async {
    stubPage(1, () async => page([1]));
    await load();
    await notifier().loadMore();
    verifyNever(
      () =>
          repo.products(query, page: 2, cancelToken: any(named: 'cancelToken')),
    );
  });

  test('a load-more error keeps the items; retryMore recovers', () async {
    stubPage(1, () async => page([1], next: 2));
    stubPage(2, () async => throw _err);
    await load();
    await notifier().loadMore();
    expect(value().moreError, _err);
    expect(value().items.map((p) => p.id), [1]);
    expect(value().loadingMore, isFalse);

    stubPage(2, () async => page([2]));
    await notifier().retryMore();
    expect(value().moreError, isNull);
    expect(value().items.map((p) => p.id), [1, 2]);
  });

  test(
    'refresh replaces items from page 1, keeping old data meanwhile',
    () async {
      stubPage(1, () async => page([1, 2], next: 2));
      stubPage(2, () async => page([3]));
      await load();
      await notifier().loadMore();

      final gate = Completer<Paged<ProductSummary>>();
      stubPage(1, () => gate.future);
      final done = notifier().refresh();
      final during = container.read(pagedProductsProvider(query));
      expect(during.isLoading, isTrue);
      expect(during.value!.items.map((p) => p.id), [1, 2, 3]);

      gate.complete(page([9, 1], next: 2));
      await done;
      expect(value().items.map((p) => p.id), [9, 1]);
    },
  );

  test('different queries have independent state', () async {
    const other = ProductQuery(q: 'cable');
    stubPage(1, () async => page([1]));
    stubPage(1, () async => page([7]), q: other);
    await load();
    await load(other);
    expect(value().items.single.id, 1);
    expect(value(other).items.single.id, 7);
  });

  test('a first-page error is an AsyncError', () async {
    stubPage(1, () async => throw _err);
    container.listen(pagedProductsProvider(query), (_, _) {});
    await expectLater(
      container.read(pagedProductsProvider(query).future),
      throwsA(_err),
    );
    expect(container.read(pagedProductsProvider(query)).error, _err);
  });

  test('dropping the listing cancels its first-page request (FR-012)',
      () async {
    CancelToken? token;
    when(
      () => repo.products(
        query,
        page: 1,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((inv) {
      token = inv.namedArguments[#cancelToken] as CancelToken?;
      return Completer<Paged<ProductSummary>>().future;
    });
    final sub = container.listen(pagedProductsProvider(query), (_, _) {});
    await pumpEventQueue();
    expect(token, isNotNull);
    expect(token!.isCancelled, isFalse);
    sub.close();
    await pumpEventQueue();
    expect(token!.isCancelled, isTrue);
  });
}
