import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/features/catalog/data/catalog_repository.dart';
import 'package:mangimall_mobile/features/catalog/data/recent_searches_store.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/search_controller.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/catalog_fakes.dart';

class _MockRepo extends Mock implements CatalogRepository {}

void main() {
  late _MockRepo repo;
  late ProviderContainer container;

  /// One completer and token per query the repository was asked for.
  late Map<ProductQuery, Completer<Paged<ProductSummary>>> replies;
  late Map<ProductQuery, CancelToken> tokens;
  late List<ProductQuery> requested;
  late ProductSearchProvider provider;

  setUpAll(() => registerFallbackValue(const ProductQuery()));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _MockRepo();
    replies = {};
    tokens = {};
    requested = [];
    when(
      () => repo.products(
        any(),
        page: any(named: 'page'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((inv) {
      final q = inv.positionalArguments.first as ProductQuery;
      requested.add(q);
      tokens[q] = inv.namedArguments[#cancelToken] as CancelToken;
      return (replies[q] = Completer()).future;
    });
  });

  /// Runs [body] in fake time with a fresh container, holding the
  /// controller the way the screen does.
  void run(
    void Function(FakeAsync async) body, {
    String? initialCategory,
  }) {
    fakeAsync((async) {
      container = ProviderContainer(
        overrides: [catalogRepositoryProvider.overrideWithValue(repo)],
      );
      provider = productSearchProvider(initialCategory);
      container.listen(provider, (_, _) {});
      body(async);
      container.dispose();
      async.flushMicrotasks();
    });
  }

  ProductSearch search() => container.read(provider.notifier);
  SearchState state() => container.read(provider);
  Future<List<String>> recent() => const RecentSearchesStore().list();

  List<String> recentNow(FakeAsync async) {
    List<String>? out;
    recent().then((v) => out = v);
    async.flushMicrotasks();
    return out!;
  }

  test('typing "cable" letter by letter sends one query, after 400 ms', () {
    run((async) {
      for (final t in ['c', 'ca', 'cab', 'cabl', 'cable']) {
        search().setText(t);
        async.elapse(const Duration(milliseconds: 100));
      }
      expect(requested, isEmpty);
      async.elapse(const Duration(milliseconds: 299));
      async.flushMicrotasks();
      expect(requested, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(requested, [const ProductQuery(q: 'cable')]);
      expect(state().query, const ProductQuery(q: 'cable'));
    });
  });

  test('a new keyword cancels the previous request', () {
    run((async) {
      search().setText('cable');
      async.elapse(ProductSearch.debounce);
      final first = tokens[const ProductQuery(q: 'cable')]!;
      expect(first.isCancelled, isFalse);
      search().setText('phone');
      async.elapse(ProductSearch.debounce);
      async.flushMicrotasks();
      expect(first.isCancelled, isTrue);
      expect(tokens[const ProductQuery(q: 'phone')]!.isCancelled, isFalse);
    });
  });

  test('a late reply for an old keyword never replaces the current results',
      () {
    run((async) {
      search().setText('cable');
      async.elapse(ProductSearch.debounce);
      search().setText('phone');
      async.elapse(ProductSearch.debounce);
      replies[const ProductQuery(q: 'phone')]!.complete(page(2));
      async.flushMicrotasks();
      replies[const ProductQuery(q: 'cable')]!.complete(page(5));
      async.flushMicrotasks();
      final shown =
          container.read(pagedProductsProvider(state().query!)).value!;
      expect(state().query, const ProductQuery(q: 'phone'));
      expect(shown.items, hasLength(2));
    });
  });

  test('setting filters re-queries at once, without the debounce', () {
    run((async) {
      search().setText('cable');
      async.elapse(ProductSearch.debounce);
      search().setFilters(categorySlug: 'phones', minPrice: 5000);
      async.flushMicrotasks();
      expect(
        requested.last,
        const ProductQuery(q: 'cable', categorySlug: 'phones', minPrice: 5000),
      );
    });
  });

  test('a starting category lists its products with an empty box', () {
    run(
      (async) {
        async.flushMicrotasks();
        expect(state().categorySlug, 'phones');
        expect(state().query, const ProductQuery(categorySlug: 'phones'));
        expect(requested, [const ProductQuery(categorySlug: 'phones')]);
      },
      initialCategory: 'phones',
    );
  });

  test('clearFilters keeps the keyword', () {
    run((async) {
      search().setText('cable');
      search().setFilters(categorySlug: 'phones', maxPrice: 20000);
      search().clearFilters();
      async.flushMicrotasks();
      expect(state().isFiltered, isFalse);
      expect(state().text, 'cable');
      expect(state().query, const ProductQuery(q: 'cable'));
    });
  });

  test('clearing the box shows the recent list again at once', () {
    run((async) {
      search().setText('cable');
      async.elapse(ProductSearch.debounce);
      search().setText('');
      expect(state().query, isNull);
    });
  });

  group('recent searches', () {
    test('a keyword is saved once its results have stayed for a moment', () {
      run((async) {
        search().setText('cable');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'cable')]!.complete(page(1));
        async.flushMicrotasks();
        expect(recentNow(async), isEmpty);
        async.elapse(ProductSearch.settle);
        expect(recentNow(async), ['cable']);
      });
    });

    test('a pause mid-word does not save the partial keyword', () {
      run((async) {
        search().setText('ca');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'ca')]!.complete(page(3));
        async.elapse(const Duration(seconds: 1));
        search().setText('cable');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'cable')]!.complete(page(1));
        async.elapse(ProductSearch.settle);
        expect(recentNow(async), ['cable']);
      });
    });

    test('a superseded keyword whose results never showed is not saved', () {
      run((async) {
        search().setText('cab');
        async.elapse(ProductSearch.debounce);
        search().setText('cable');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'cable')]!.complete(page(1));
        replies[const ProductQuery(q: 'cab')]!.complete(page(1));
        async.elapse(ProductSearch.settle);
        expect(recentNow(async), ['cable']);
      });
    });

    test('clearing the box before the moment passes does not save', () {
      run((async) {
        search().setText('cable');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'cable')]!.complete(page(1));
        async.elapse(const Duration(seconds: 1));
        search().setText('');
        async.elapse(ProductSearch.settle);
        expect(recentNow(async), isEmpty);
      });
    });

    test('a failed search is not saved', () {
      run((async) {
        search().setText('cable');
        async.elapse(ProductSearch.debounce);
        replies[const ProductQuery(q: 'cable')]!.completeError(
          DioException(requestOptions: RequestOptions()),
        );
        async.elapse(ProductSearch.settle);
        expect(recentNow(async), isEmpty);
      });
    });

    test('submit saves at once, without waiting for results', () {
      run((async) {
        search().setText('cable');
        search().submit();
        async.flushMicrotasks();
        expect(requested, [const ProductQuery(q: 'cable')]);
        expect(recentNow(async), ['cable']);
      });
    });
  });
}
