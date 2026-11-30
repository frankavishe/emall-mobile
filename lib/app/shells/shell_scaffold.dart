import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/verify_email_banner.dart';

/// One bottom-navigation destination of a shell.
typedef ShellTab = ({IconData icon, IconData selectedIcon, String label});

/// The scaffold every role shell uses. Shell-wide banners (e.g. the
/// unverified-email banner, US3) are mounted here only.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.body,
    required this.navigationBar,
  });

  final Widget body;
  final Widget navigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SafeArea(bottom: false, child: VerifyEmailBanner()),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: navigationBar,
    );
  }
}

/// A shell built from a go_router [StatefulNavigationShell] and its [tabs].
class TabbedShell extends StatelessWidget {
  const TabbedShell({
    super.key,
    required this.navigationShell,
    required this.tabs,
  });

  final StatefulNavigationShell navigationShell;
  final List<ShellTab> tabs;

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      body: navigationShell,
      navigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
            ),
        ],
      ),
    );
  }
}
