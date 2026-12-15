import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/catalog/data/catalog_repository.dart';
import 'package:mangimall_mobile/features/catalog/domain/catalog_failures.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_detail.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/domain/review.dart';
import 'package:mangimall_mobile/features/catalog/presentation/image_viewer.dart';
import 'package:mangimall_mobile/features/catalog/presentation/product_screen.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/catalog_image.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_page_skeleton.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/related_row.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/catalog_fakes.dart';

class _MockRepo extends Mock implements CatalogRepository {}

final _reviews = [
  Review(
    id: 2,
    authorName: 'Asha M.',
    rating: 5,
    comment: 'Beautiful fabric',
    createdAt: DateTime.utc(2026, 9, 20, 22, 30), // 21 Sep in EAT
  ),
  Review(
    id: 1,
    authorName: 'Juma K.',
    rating: 4,
    createdAt: DateTime.utc(2026, 9, 1, 8),
  ),
];

void main() {
  late _MockRepo repo;
  late List<String> visited;

  setUp(() {
    repo = _MockRepo();
    when(() => repo.related(any())).thenAnswer((_) async => const []);
  });

  /// Opens [location] (default `/products/7`) above a Home page, so the
  /// product page can pop. With [asRoot] it is the only page instead.
  Future<void> pump(
    WidgetTester tester, {
    String location = '/products/7',
    bool asRoot = false,
    bool settle = true,
  }) async {
    // A tall phone, so the whole page is built without scrolling.
    tester.view.physicalSize = const Size(1260, 4800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    visited = [];
    GoRoute stub(String path, String label) => GoRoute(
      path: path,
      builder: (_, state) {
        visited.add(state.uri.toString());
        return Scaffold(body: Text(label));
      },
    );
    final router = GoRouter(
      initialLocation: asRoot ? location : '/shop/home',
      routes: [
        stub('/shop/home', 'HOME PAGE'),
        stub('/shops/:id', 'SHOP PAGE'),
        GoRoute(
          path: '/products/:id',
          builder: (_, state) =>
              ProductScreen(id: int.tryParse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/products/:id/images',
          builder: (_, state) => ProductImagesRoute(
            id: int.tryParse(state.pathParameters['id']!),
            index: int.tryParse(state.uri.queryParameters['i'] ?? '') ?? 0,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    if (!asRoot) {
      await tester.pump();
      router.push(location);
    }
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  void serve(ProductDetail detail) =>
      when(() => repo.product(detail.id)).thenAnswer((_) async => detail);

  testWidgets('shows a skeleton while loading', (tester) async {
    final pending = Completer<ProductDetail>();
    when(() => repo.product(7)).thenAnswer((_) => pending.future);
    await pump(tester, settle: false);
    expect(find.byType(ProductPageSkeleton), findsOneWidget);
    expect(find.text('Add to cart'), findsNothing);
    pending.complete(productDetail());
    await tester.pumpAndSettle();
    expect(find.byType(ProductPageSkeleton), findsNothing);
  });

  testWidgets('shows name, price, stock, category and description', (
    tester,
  ) async {
    serve(productDetail());
    await pump(tester);
    expect(find.text('Kitenge dress'), findsOneWidget);
    expect(find.text('TZS 45,000'), findsOneWidget);
    expect(find.text('In stock'), findsOneWidget);
    expect(find.text('Fashion'), findsOneWidget);
    expect(find.text('Hand-made cotton dress.'), findsOneWidget);
  });

  testWidgets('a 3-image carousel shows "1 / 3" and swiping updates it', (
    tester,
  ) async {
    serve(productDetail(images: 3));
    await pump(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('tapping an image opens the viewer at that image', (
    tester,
  ) async {
    serve(productDetail(images: 3));
    await pump(tester);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PageView));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsWidgets);
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsNothing);
    expect(find.text('Kitenge dress'), findsOneWidget);
  });

  testWidgets('0 images shows the brand placeholder without an indicator', (
    tester,
  ) async {
    serve(productDetail());
    await pump(tester);
    expect(find.byType(CatalogImagePlaceholder), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.textContaining(' / '), findsNothing);
  });

  testWidgets('the rating summary and reviews', (tester) async {
    serve(productDetail(reviews: _reviews, averageRating: 4.5));
    await pump(tester);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(2 reviews)'), findsOneWidget);
    expect(find.text('Asha M.'), findsOneWidget);
    expect(find.text('Beautiful fabric'), findsOneWidget);
    expect(find.text('21 Sep 2026'), findsOneWidget);
    expect(find.text('Juma K.'), findsOneWidget);
    expect(find.text('1 Sep 2026'), findsOneWidget);
    expect(find.byType(ReviewStars), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('Rated 5 out of 5')), findsOneWidget);
    expect(find.text('No reviews yet'), findsNothing);
  });

  testWidgets('0 reviews shows "No reviews yet" and no stars', (tester) async {
    serve(productDetail());
    await pump(tester);
    expect(find.text('No reviews yet'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.byType(ReviewStars), findsNothing);
  });

  testWidgets('CatalogNotFound shows no-longer-available with Back to Home', (
    tester,
  ) async {
    when(() => repo.product(7)).thenThrow(const CatalogNotFound());
    await pump(tester);
    expect(find.text(ProductScreen.notFoundText), findsOneWidget);
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('another error shows the message with Retry', (tester) async {
    var calls = 0;
    when(() => repo.product(7)).thenAnswer((_) async {
      if (calls++ == 0) {
        throw const ApiException(kind: ApiErrorKind.server, message: 'boom');
      }
      return productDetail();
    });
    await pump(tester);
    expect(find.text('boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Kitenge dress'), findsOneWidget);
  });

  testWidgets('a non-numeric id shows not found without a request', (
    tester,
  ) async {
    await pump(tester, location: '/products/abc');
    expect(find.text(ProductScreen.notFoundText), findsOneWidget);
    verifyNever(() => repo.product(any()));
    verifyNever(() => repo.related(any()));
  });

  group('related row', () {
    testWidgets('shows related products that open their pages', (tester) async {
      serve(productDetail());
      serve(productDetail(id: 2));
      when(
        () => repo.related(7),
      ).thenAnswer((_) async => <ProductSummary>[product(2), product(3)]);
      await pump(tester);
      expect(find.text(RelatedRow.title), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(ProductCard).first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(ProductCard), findsNWidgets(2));
      await tester.tap(find.byType(ProductCard).first);
      await tester.pumpAndSettle();
      verify(() => repo.product(2)).called(1);
    });

    testWidgets('is hidden when empty', (tester) async {
      serve(productDetail());
      await pump(tester);
      expect(find.text(RelatedRow.title), findsNothing);
    });

    testWidgets('is hidden when loading fails', (tester) async {
      serve(productDetail());
      when(() => repo.related(7)).thenThrow(
        const ApiException(kind: ApiErrorKind.server, message: 'boom'),
      );
      await pump(tester);
      expect(find.text(RelatedRow.title), findsNothing);
      expect(find.text('Kitenge dress'), findsOneWidget);
    });
  });

  testWidgets('Add to cart says the cart is coming soon', (tester) async {
    serve(productDetail());
    await pump(tester);
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    expect(find.text(ProductScreen.comingSoonText), findsOneWidget);
  });

  testWidgets('the coming-soon SnackBar does not follow onto the viewer',
      (tester) async {
    serve(productDetail(images: 2));
    await pump(tester);
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    expect(find.text(ProductScreen.comingSoonText), findsOneWidget);
    await tester.tap(find.byType(PageView));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.text(ProductScreen.comingSoonText), findsNothing);
  });

  testWidgets('out of stock disables the button and says so', (tester) async {
    serve(productDetail(inStock: false));
    await pump(tester);
    final button = find.ancestor(
      of: find.text('Out of stock').last,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(button, findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);
    expect(find.text('Add to cart'), findsNothing);
  });

  group('shop row', () {
    testWidgets('shows initials and the name, and pushes /shops/<id>', (
      tester,
    ) async {
      serve(productDetail());
      await pump(tester);
      expect(find.text('MS'), findsOneWidget);
      expect(find.text('Mama Shop'), findsOneWidget);
      await tester.tap(find.text('Mama Shop'));
      await tester.pumpAndSettle();
      expect(visited, contains('/shops/3'));
      expect(find.text('SHOP PAGE'), findsOneWidget);
    });

    testWidgets('shows the logo when there is one', (tester) async {
      serve(productDetail(shopLogoUrl: 'https://x.test/logo.png'));
      await pump(tester);
      expect(find.text('MS'), findsNothing);
      final avatar = find.byType(CircleAvatar);
      expect(
        find.descendant(of: avatar, matching: find.byType(CatalogImage)),
        findsOneWidget,
      );
    });
  });

  group('as the root page (deep link)', () {
    testWidgets('the back button goes to Home', (tester) async {
      serve(productDetail());
      await pump(tester, asRoot: true);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME PAGE'), findsOneWidget);
    });

    testWidgets('system back goes to Home', (tester) async {
      serve(productDetail());
      await pump(tester, asRoot: true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME PAGE'), findsOneWidget);
    });

    testWidgets('the image viewer opened directly closes to the product', (
      tester,
    ) async {
      serve(productDetail(images: 2));
      await pump(tester, location: '/products/7/images?i=1', asRoot: true);
      expect(find.text('2 / 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Kitenge dress'), findsOneWidget);
    });
  });

  testWidgets('from a pushed page, back pops to the page below', (
    tester,
  ) async {
    serve(productDetail());
    await pump(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('HOME PAGE'), findsOneWidget);
    expect(find.text('Kitenge dress'), findsNothing);
  });
}
