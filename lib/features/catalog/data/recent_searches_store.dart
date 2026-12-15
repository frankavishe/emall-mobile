import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/auth_controller.dart';

part 'recent_searches_store.g.dart';

/// Recent search keywords, on this device only (FR-015, research R5):
/// newest first, at most [limit], no case-insensitive duplicates. Not secret,
/// so plain preferences are fine (Constitution II).
class RecentSearchesStore {
  const RecentSearchesStore();

  static const key = 'catalog.recent_searches';
  static const limit = 10;

  Future<List<String>> list() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? const [];
  }

  /// Trims [keyword] and puts it first, replacing an earlier spelling of the
  /// same keyword. Empty keywords are ignored.
  Future<void> add(String keyword) async {
    final kw = keyword.trim();
    if (kw.isEmpty) return;
    final lower = kw.toLowerCase();
    final next = [
      kw,
      ...(await list()).where((k) => k.toLowerCase() != lower),
    ].take(limit).toList();
    await (await SharedPreferences.getInstance()).setStringList(key, next);
  }

  Future<void> remove(String keyword) async {
    final next = (await list()).where((k) => k != keyword).toList();
    await (await SharedPreferences.getInstance()).setStringList(key, next);
  }

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(key);
}

/// The store. Building it registers [RecentSearchesStore.clear] as a
/// sign-out hook, so the list is wiped on sign-out and when the session ends
/// (FR-015). `App` reads it at launch.
@Riverpod(keepAlive: true)
RecentSearchesStore recentSearchesStore(Ref ref) {
  const store = RecentSearchesStore();
  ref.read(signOutHooksProvider).add(() async {
    await store.clear();
    ref.invalidate(recentSearchesProvider);
  });
  return store;
}

/// The recent keywords, for the Search screen. Invalidate after a change.
@riverpod
Future<List<String>> recentSearches(Ref ref) =>
    ref.watch(recentSearchesStoreProvider).list();
