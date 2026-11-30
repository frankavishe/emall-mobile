import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/app/theme.dart';
import 'package:mangimall_mobile/features/auth/domain/shop_summary.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/vendor_status/data/vendor_shops_repository.dart';
import 'package:mangimall_mobile/features/vendor_status/presentation/vendor_home_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockVendorShopsRepository extends Mock
    implements VendorShopsRepository {}

ShopSummary shop(
  int id,
  ShopStatus status, {
  String? reason,
  BusinessType type = BusinessType.goods,
}) =>
    ShopSummary(
      id: id,
      name: 'Shop $id',
      status: status,
      statusReason: reason,
      businessType: type,
    );

void main() {
  late MockVendorShopsRepository repo;

  setUp(() => repo = MockVendorShopsRepository());

  Future<void> pump(WidgetTester tester, List<ShopSummary> shops) async {
    when(() => repo.fetchShops()).thenAnswer((_) async => shops);
    await tester.pumpWidget(ProviderScope(
      overrides: [vendorShopsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: ThemeData(extensions: const [StatusColors.brand]),
        home: const VendorHomeScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('a PENDING shop shows "Pending approval" and locked tools',
      (tester) async {
    await pump(tester, [shop(1, ShopStatus.pending)]);
    expect(find.text('Shop 1'), findsOneWidget);
    expect(find.text('Pending approval'), findsOneWidget);
    expect(find.text(VendorHomeScreen.lockedMessage), findsOneWidget);
    for (final tool in ['Products', 'Orders', 'Earnings']) {
      final tile = tester.widget<ListTile>(
        find.ancestor(of: find.text(tool), matching: find.byType(ListTile)),
      );
      expect(tile.enabled, isFalse, reason: tool);
    }
  });

  testWidgets('a REJECTED shop shows the status reason', (tester) async {
    await pump(tester, [
      shop(1, ShopStatus.rejected, reason: 'Business licence is unreadable.'),
    ]);
    expect(find.text('Rejected'), findsOneWidget);
    expect(
      find.text('Reason: Business licence is unreadable.'),
      findsOneWidget,
    );
    expect(find.text(VendorHomeScreen.lockedMessage), findsOneWidget);
  });

  testWidgets('one APPROVED shop among several unlocks the tools',
      (tester) async {
    await pump(tester, [
      shop(1, ShopStatus.pending),
      shop(2, ShopStatus.approved, type: BusinessType.services),
      shop(3, ShopStatus.rejected),
    ]);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text(VendorHomeScreen.lockedMessage), findsNothing);
    final tile = tester.widget<ListTile>(
      find.ancestor(of: find.text('Products'), matching: find.byType(ListTile)),
    );
    expect(tile.enabled, isTrue);
  });

  testWidgets('pull-to-refresh refetches the shops', (tester) async {
    await pump(tester, [shop(1, ShopStatus.pending)]);
    verify(() => repo.fetchShops()).called(1);

    when(() => repo.fetchShops())
        .thenAnswer((_) async => [shop(1, ShopStatus.approved)]);
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(() => repo.fetchShops()).called(1);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text(VendorHomeScreen.lockedMessage), findsNothing);
  });

  testWidgets('returning to the foreground refetches the shops',
      (tester) async {
    await pump(tester, [shop(1, ShopStatus.pending)]);
    verify(() => repo.fetchShops()).called(1);

    when(() => repo.fetchShops())
        .thenAnswer((_) async => [shop(1, ShopStatus.approved)]);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    verify(() => repo.fetchShops()).called(1);
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('no shops shows the empty message', (tester) async {
    await pump(tester, []);
    expect(find.textContaining('No shops found'), findsOneWidget);
  });
}
