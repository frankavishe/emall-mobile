import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/features/catalog/data/recent_searches_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = RecentSearchesStore();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts empty', () async {
    expect(await store.list(), isEmpty);
  });

  test('trims, and ignores empty keywords', () async {
    await store.add('  cable  ');
    await store.add('   ');
    await store.add('');
    expect(await store.list(), ['cable']);
  });

  test('newest first; a case-insensitive repeat moves to the top', () async {
    await store.add('cable');
    await store.add('phone');
    await store.add('Cable');
    expect(await store.list(), ['Cable', 'phone']);
  });

  test('keeps at most 10', () async {
    for (var i = 1; i <= 12; i++) {
      await store.add('kw$i');
    }
    final list = await store.list();
    expect(list, hasLength(10));
    expect(list.first, 'kw12');
    expect(list.last, 'kw3');
  });

  test('remove removes one; clear removes all', () async {
    await store.add('a');
    await store.add('b');
    await store.add('c');
    await store.remove('b');
    expect(await store.list(), ['c', 'a']);
    await store.clear();
    expect(await store.list(), isEmpty);
  });

  test('stored under catalog.recent_searches', () async {
    await store.add('cable');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('catalog.recent_searches'), ['cable']);
  });

  test('survives a new store instance (restart)', () async {
    await store.add('cable');
    expect(await const RecentSearchesStore().list(), ['cable']);
  });
}
