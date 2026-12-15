import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../core/widgets/offline_banner.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/catalog/data/recent_searches_store.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    // Registers the recent-searches sign-out hook (002 FR-015).
    ref.read(recentSearchesStoreProvider);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// T050: retry an offline restore, or re-check the signed-in user so role
  /// changes and server-side session ends are picked up.
  Future<void> _onResume() async {
    final auth = ref.read(authControllerProvider).value;
    final controller = ref.read(authControllerProvider.notifier);
    if (auth is AuthOfflineRestore) {
      await controller.retryRestore();
    } else if (auth is AuthAuthenticated) {
      try {
        await controller.refreshUser();
      } on ApiException {
        // A 401 already ended the session via the auth interceptor; offline
        // errors are shown by the banner.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MangiMall',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          OfflineBanner(child: child ?? const SizedBox.shrink()),
    );
  }
}
