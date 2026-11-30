import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'shell_scaffold.dart';

/// Rider shell: a deliveries placeholder and Account.
class RiderShell extends StatelessWidget {
  const RiderShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<ShellTab> tabs = [
    (
      icon: Icons.delivery_dining_outlined,
      selectedIcon: Icons.delivery_dining,
      label: 'Deliveries',
    ),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Account'),
  ];

  @override
  Widget build(BuildContext context) =>
      TabbedShell(navigationShell: navigationShell, tabs: tabs);
}
