import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'shell_scaffold.dart';

/// Customer (and vendor-in-shopper-mode) shell: Home, Categories, Cart,
/// Orders, Account.
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<ShellTab> tabs = [
    (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
    (
      icon: Icons.category_outlined,
      selectedIcon: Icons.category,
      label: 'Categories',
    ),
    (
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
      label: 'Cart',
    ),
    (
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Orders',
    ),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Account'),
  ];

  @override
  Widget build(BuildContext context) =>
      TabbedShell(navigationShell: navigationShell, tabs: tabs);
}
