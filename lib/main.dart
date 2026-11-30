import 'package:flutter/material.dart';

/// Temporary bootstrap. Replaced by `ProviderScope(child: App())` in T035
/// (specs/001-foundation-auth/tasks.md).
void main() {
  runApp(const _BootstrapPlaceholder());
}

class _BootstrapPlaceholder extends StatelessWidget {
  const _BootstrapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'MangiMall',
      home: Scaffold(body: Center(child: Text('MangiMall'))),
    );
  }
}
