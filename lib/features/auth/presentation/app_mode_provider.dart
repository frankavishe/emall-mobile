import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_mode.dart';

/// The vendor's active shell (research R4). In memory only; `reset()` is
/// called on each sign-in so vendors start in Seller mode.
final appModeProvider =
    NotifierProvider<AppModeNotifier, AppMode>(AppModeNotifier.new);

class AppModeNotifier extends Notifier<AppMode> {
  @override
  AppMode build() => AppMode.seller;

  void set(AppMode mode) => state = mode;

  void toggle() =>
      state = state == AppMode.seller ? AppMode.shopper : AppMode.seller;

  void reset() => state = AppMode.seller;
}
