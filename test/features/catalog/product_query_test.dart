import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_query.dart';

void main() {
  group('validate', () {
    test('negative values', () {
      expect(ProductQuery.validate(-1, null), PriceRangeError.negative);
      expect(ProductQuery.validate(null, -5), PriceRangeError.negative);
    });
    test('min above max', () {
      expect(ProductQuery.validate(5000, 1000), PriceRangeError.minAboveMax);
    });
    test('valid ranges', () {
      expect(ProductQuery.validate(null, null), isNull);
      expect(ProductQuery.validate(1000, null), isNull);
      expect(ProductQuery.validate(null, 1000), isNull);
      expect(ProductQuery.validate(1000, 1000), isNull);
      expect(ProductQuery.validate(0, 5000), isNull);
    });
  });

  group('toQueryParameters', () {
    test('only non-null values plus paging', () {
      expect(const ProductQuery().toQueryParameters(page: 2), {
        'page': 2,
        'page_size': 20,
      });
      expect(
        const ProductQuery(
          q: '  cable ',
          categorySlug: 'phones',
          minPrice: 1000,
          maxPrice: 20000,
          shopId: 5,
        ).toQueryParameters(),
        {
          'q': 'cable',
          'category': 'phones',
          'min_price': 1000,
          'max_price': 20000,
          'shop': 5,
          'page': 1,
          'page_size': 20,
        },
      );
    });
    test('an empty keyword is omitted', () {
      expect(const ProductQuery(q: '   ').toQueryParameters(), {
        'page': 1,
        'page_size': 20,
      });
    });
  });

  test('equal queries are == (family key)', () {
    expect(
      const ProductQuery(q: 'a', categorySlug: 'b'),
      const ProductQuery(q: 'a', categorySlug: 'b'),
    );
    expect(
      const ProductQuery(q: 'a').hashCode,
      const ProductQuery(q: 'a').hashCode,
    );
  });

  test('isFiltered is true only for category, min or max', () {
    expect(const ProductQuery().isFiltered, isFalse);
    expect(const ProductQuery(q: 'x').isFiltered, isFalse);
    expect(const ProductQuery(shopId: 5).isFiltered, isFalse);
    expect(const ProductQuery(categorySlug: 'x').isFiltered, isTrue);
    expect(const ProductQuery(minPrice: 1).isFiltered, isTrue);
    expect(const ProductQuery(maxPrice: 1).isFiltered, isTrue);
  });
}
