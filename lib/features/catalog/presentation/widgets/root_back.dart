import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';

/// Leaves a catalog detail page. Pops when there is a page below. When it was
/// opened as the root (a deep link), goes to Home instead (navigation.md
/// "Back from a root detail page").
void leaveDetailPage(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.shopHome);
  }
}

/// Sends the system back gesture to Home when this page is the root, rather
/// than closing the app.
class RootBackScope extends StatelessWidget {
  const RootBackScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.shopHome);
      },
      child: child,
    );
  }
}

/// An AppBar back button that also works when the page is the root.
class RootBackButton extends StatelessWidget {
  const RootBackButton({super.key});

  @override
  Widget build(BuildContext context) =>
      BackButton(onPressed: () => leaveDetailPage(context));
}
