import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/catalog/domain/category.dart';
import 'package:mangimall_mobile/features/catalog/domain/paged.dart';
import 'package:mangimall_mobile/features/catalog/domain/product_summary.dart';
import 'package:mangimall_mobile/features/catalog/presentation/categories_provider.dart';
import 'package:mangimall_mobile/features/catalog/presentation/home_screen.dart';
import 'package:mangimall_mobile/features/catalog/presentation/paged_products_notifier.dart';
import 'package:mangimall_mobile/features/catalog/presentation/widgets/product_card.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/catalog_fakes.dart';

class _FixedAuth extends AuthController {
  _FixedAuth(this.initial);
  final AuthState initial;

  @override
  Future<AuthState> build() async => initial;
}

const _categories = [
  Category(
    slug: 'electronics',
    name: 'Electronics',
    children: [Category(slug: 'phones', name: 'Phones')],
  ),
  Category(slug: 'fashion', name: 'Fashion'),
];

void main() {
  late List<String> visited;

  Future<void> pumpHome(
    WidgetTester tester, {
    AuthState auth = const AuthState.unauthenticated(),
    Future<Paged<ProductSummary>> Function()? products,
  }) async {
    visited = [];
    GoRoute stub(String path, String label) => GoRoute(
          path: path,
          builder: (_, state) {
            visited.add(state.uri.toString());
            return Text(label);
          },
        );
    final router = GoRouter(
      initialLocation: '/shop/home',
      routes: [
        GoRoute(path: '/shop/home', builder: (_, _) => const HomeScreen()),
        stub('/search', 'SEARCH PAGE'),
        stub('/shops', 'SHOPS PAGE'),
        stub('/sign-in', 'SIGN IN PAGE'),
        stub('/categories/:slug', 'CATEGORY PAGE'),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FixedAuth(auth)),
          categoriesProvider.overrideWith((_) async => _categories),
          pagedProductsProvider.overrideWith2(
            (_) => FakePaged(products ?? () async => page(4)),
          ),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the search field pushes /search', (tester) async {
    await pumpHome(tester);
    expect(find.text('Search products'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-search')));
    await tester.pumpAndSettle();
    expect(find.text('SEARCH PAGE'), findsOneWidget);
    expect(visited.single, '/search');
  });

  testWidgets('the Shops action has a tooltip and opens /shops',
      (tester) async {
    await pumpHome(tester);
    expect(find.byTooltip('Shops'), findsOneWidget);
    await tester.tap(find.byTooltip('Shops'));
    await tester.pumpAndSettle();
    expect(visited.single, '/shops');
  });

  testWidgets('a guest sees Sign in, which carries from=/shop/home',
      (tester) async {
    await pumpHome(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(visited.single, '/sign-in?from=/shop/home');
  });

  testWidgets('a customer sees no Sign in', (tester) async {
    await pumpHome(
      tester,
      auth: AuthState.authenticated(userWith([UserRole.customer])),
    );
    expect(find.widgetWithText(TextButton, 'Sign in'), findsNothing);
    expect(find.byType(ProductCard), findsWidgets);
  });

  testWidgets('chips show top-level categories and open their listing',
      (tester) async {
    await pumpHome(tester);
    expect(find.widgetWithText(ChoiceChip, 'Electronics'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Fashion'), findsOneWidget);
    expect(find.text('Phones'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Fashion'));
    await tester.pumpAndSettle();
    expect(find.text('CATEGORY PAGE'), findsOneWidget);
    expect(visited.single, '/categories/fashion?name=Fashion');
  });

  testWidgets('renders products with a low-stock badge', (tester) async {
    await pumpHome(
      tester,
      products: () async => Paged(
        items: [
          product(1),
          product(2).copyWith(lowStock: true, stockQuantity: 3),
        ],
        nextPage: null,
        total: 2,
      ),
    );
    expect(find.byType(ProductCard), findsNWidgets(2));
    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Only 3 left'), findsOneWidget);
  });

  testWidgets('the empty state', (tester) async {
    await pumpHome(tester, products: () async => page(0));
    expect(find.text(HomeScreen.emptyText), findsOneWidget);
  });

  testWidgets('the offline state with Retry', (tester) async {
    await pumpHome(
      tester,
      products: () async => throw const ApiException(
        kind: ApiErrorKind.network,
        message: ApiException.offlineMessage,
      ),
    );
    expect(find.text(ApiException.offlineMessage), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Retry'), findsOneWidget);
  });
}
