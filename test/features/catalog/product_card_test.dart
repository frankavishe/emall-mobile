import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/catalog_image.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';

const _cable = ProductSummary(
  id: 1,
  name: 'USB-C Cable',
  priceTzs: 9500,
  inStock: true,
  stockQuantity: 40,
  shopName: "Kofi's Electronics",
);

Future<void> pumpCard(
  WidgetTester tester,
  ProductSummary p, {
  VoidCallback? onTap,
}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 290,
              child: ProductCard(product: p, onTap: onTap ?? () {}),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('shows name, TZS price and shop', (tester) async {
    await pumpCard(tester, _cable.copyWith(priceTzs: 12500));
    expect(find.text('USB-C Cable'), findsOneWidget);
    expect(find.text('TZS 12,500'), findsOneWidget);
    expect(find.text("Kofi's Electronics"), findsOneWidget);
    final name = tester.widget<Text>(find.text('USB-C Cable'));
    expect(name.maxLines, 2);
    expect(name.overflow, TextOverflow.ellipsis);
  });

  testWidgets('rating and count only when reviewed', (tester) async {
    await pumpCard(tester, _cable);
    expect(find.byIcon(Icons.star_rounded), findsNothing);

    await pumpCard(tester, _cable.copyWith(averageRating: 4.5, reviewCount: 2));
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(2)'), findsOneWidget);
  });

  testWidgets('stock badges', (tester) async {
    await pumpCard(tester, _cable.copyWith(inStock: false, stockQuantity: 0));
    expect(find.text('Out of stock'), findsOneWidget);

    await pumpCard(tester, _cable.copyWith(lowStock: true, stockQuantity: 3));
    expect(find.text('Only 3 left'), findsOneWidget);

    await pumpCard(tester, _cable);
    expect(find.text('Out of stock'), findsNothing);
    expect(find.textContaining('left'), findsNothing);
  });

  testWidgets('a null thumbnail shows the brand placeholder', (tester) async {
    await pumpCard(tester, _cable);
    expect(find.byType(CatalogImagePlaceholder), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('one semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, _cable);
    expect(
      find.bySemanticsLabel("USB-C Cable, TZS 9,500, Kofi's Electronics"),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping calls onTap', (tester) async {
    var taps = 0;
    await pumpCard(tester, _cable, onTap: () => taps++);
    await tester.tap(find.byType(ProductCard));
    expect(taps, 1);
  });
}
