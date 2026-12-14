import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/catalog/data/catalog_api.dart';
import 'package:mangimall_mobile/features/catalog/data/catalog_repository.dart';
import 'package:mangimall_mobile/features/catalog/domain/catalog_failures.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/domain/shop.dart';

import '../../helpers/fake_adapter.dart';

// Fixtures: contracts/catalog-api.md §1–6.
const _categories = [
  {
    'name': 'Electronics',
    'slug': 'electronics',
    'children': [
      {'name': 'Phones', 'slug': 'phones'},
    ],
  },
];

const _item = {
  'id': 1,
  'name': 'USB-C Cable',
  'price': '9500.00',
  'category': 'phones',
  'in_stock': true,
  'stock_quantity': 3,
  'low_stock': true,
  'shop_name': "Kofi's Electronics",
  'shop_logo_url': 'http://x/shops/logos/x.png',
  'thumbnail_url': 'http://x/products/1/a.jpg',
  'average_rating': 4.5,
  'review_count': 2,
};

Map<String, dynamic> _page({
  String? next,
  List<Object> results = const [_item],
}) =>
    {'count': 21, 'next': next, 'previous': null, 'results': results};

const _detail = {
  'id': 1,
  'name': 'USB-C Cable',
  'description': '1m braided cable',
  'price': '9500.00',
  'category': {'name': 'Phones', 'slug': 'phones', 'parent': 'electronics'},
  'stock_status': 'in_stock',
  'shop': {
    'id': 5,
    'name': "Kofi's Electronics",
    'business_type': 'GOODS',
    'logo_url': null,
    'primary_color': '#0f2a4a',
    'accent_color': '',
  },
  'images': [
    {'id': 2, 'url': 'http://x/b.jpg', 'position': 1},
    {'id': 1, 'url': 'http://x/a.jpg', 'position': 0},
  ],
  'average_rating': 4.5,
  'review_count': 2,
  'reviews': [
    {
      'id': 9,
      'customer_display_name': 'Ama O.',
      'rating': 5,
      'comment': 'Works great.',
      'created_at': '2026-09-20T08:00:00Z',
    },
    {
      'id': 8,
      'customer_display_name': 'Juma K.',
      'rating': 4,
      'comment': '',
      'created_at': '2026-09-19T08:00:00Z',
    },
  ],
};

const _shop = {
  'id': 5,
  'name': "Kofi's Electronics",
  'business_type': 'GOODS',
  'logo_url': null,
  'primary_color': '#0f2a4a',
  'accent_color': '#2dd4bf',
  'description': 'Phones and accessories',
  'product_count': 12,
  'service_count': 0,
};

void main() {
  late FakeAdapter server;
  late CatalogRepository repo;

  void serve(FakeResponse Function(RequestOptions) handler) {
    server = FakeAdapter(handler);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/'))
      ..httpClientAdapter = server;
    repo = CatalogRepository(CatalogApi(dio));
  }

  test('categories: kind=PRODUCT, tree mapped', () async {
    serve((_) => FakeResponse(200, _categories));
    final list = await repo.categories();
    expect(list.single.name, 'Electronics');
    expect(list.single.children.single.slug, 'phones');
    final r = server.requests.single;
    expect(r.path, 'catalog/categories');
    expect(r.queryParameters, {'kind': 'PRODUCT'});
  });

  test('products: mapped, with paging from next', () async {
    serve(
      (o) => FakeResponse(
        200,
        o.queryParameters['page'] == 1
            ? _page(next: 'http://x/api/catalog/products?page=2')
            : _page(),
      ),
    );
    final first = await repo.products(const ProductQuery(q: 'cable'));
    final p = first.items.single;
    expect(p.priceTzs, 9500);
    expect(p.inStock, isTrue);
    expect(p.stockBadge, const StockBadge.lowStock(3));
    expect(p.averageRating, 4.5);
    expect(first.nextPage, 2);
    expect(first.total, 21);

    final last = await repo.products(const ProductQuery(q: 'cable'), page: 2);
    expect(last.nextPage, isNull);

    final r = server.requests.first;
    expect(r.path, 'catalog/products');
    expect(r.queryParameters, {'q': 'cable', 'page': 1, 'page_size': 20});
  });

  test('product detail: stock, colours, comments, image order', () async {
    serve((_) => FakeResponse(200, _detail));
    final d = await repo.product(1);
    expect(d.priceTzs, 9500);
    expect(d.inStock, isTrue);
    expect(d.category!.parentSlug, 'electronics');
    expect(d.shop.primaryColor, const Color(0xFF0F2A4A));
    expect(d.shop.accentColor, isNull);
    expect(d.shop.businessType, BusinessType.goods);
    expect(d.images.map((i) => i.position), [0, 1]);
    expect(d.reviews.first.comment, 'Works great.');
    expect(d.reviews.last.comment, isNull);
    expect(d.reviews.first.createdAt, DateTime.utc(2026, 9, 20, 8));
    expect(server.requests.single.path, 'catalog/products/1');
  });

  test('out_of_stock maps to inStock false', () async {
    serve(
      (_) => FakeResponse(200, {..._detail, 'stock_status': 'out_of_stock'}),
    );
    expect((await repo.product(1)).inStock, isFalse);
  });

  test('related and shops', () async {
    serve(
      (o) => switch (o.path) {
        'catalog/products/1/related' => FakeResponse(200, [_item]),
        'catalog/shops' => FakeResponse(200, _page(results: [_shop])),
        'catalog/shops/5' => FakeResponse(200, _shop),
        _ => FakeResponse(500),
      },
    );
    expect((await repo.related(1)).single.id, 1);
    final shops = await repo.shops(q: 'kofi');
    expect(shops.items.single.productCount, 12);
    expect(shops.items.single.accentColor, const Color(0xFF2DD4BF));
    expect(shops.items.single.initials, 'KE');
    final profile = await repo.shop(5);
    expect(profile.description, 'Phones and accessories');
  });

  test('404 on detail, related and shop -> CatalogNotFound', () async {
    serve((_) => FakeResponse(404, {'detail': 'Not found.'}));
    await expectLater(repo.product(1), throwsA(isA<CatalogNotFound>()));
    await expectLater(repo.related(1), throwsA(isA<CatalogNotFound>()));
    await expectLater(repo.shop(5), throwsA(isA<CatalogNotFound>()));
  });

  test('500 -> ApiException (not CatalogNotFound)', () async {
    serve((_) => FakeResponse(500));
    await expectLater(
      repo.products(const ProductQuery()),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.server)
            .having((e) => e is CatalogNotFound, 'not found', isFalse),
      ),
    );
  });

  test('no trailing slashes and no Authorization header', () async {
    serve(
      (o) => FakeResponse(200, o.path.endsWith('related') ? [_item] : _detail),
    );
    await repo.product(1);
    await repo.related(1);
    for (final r in server.requests) {
      expect(r.path.endsWith('/'), isFalse);
      expect(r.headers.containsKey('Authorization'), isFalse);
    }
  });
}
