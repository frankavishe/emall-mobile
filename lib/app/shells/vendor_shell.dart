import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'shell_scaffold.dart';

/// Vendor shell in Seller mode: Seller home and Account.
class VendorShell extends StatelessWidget {
  const VendorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<ShellTab> tabs = [
    (icon: Icons.storefront_outlined, selectedIcon: Icons.storefront, label: 'Shop'),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Account'),
  ];

  @override
  Widget build(BuildContext context) =>
      TabbedShell(navigationShell: navigationShell, tabs: tabs);
}
