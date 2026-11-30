import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockStorage storage;
  late TokenStore store;

  setUp(() {
    storage = _MockStorage();
    store = TokenStore(storage);
  });

  test('readRefresh reads mm_refresh_token', () async {
    when(() => storage.read(key: 'mm_refresh_token'))
        .thenAnswer((_) async => 'r1');
    expect(await store.readRefresh(), 'r1');
    verify(() => storage.read(key: 'mm_refresh_token')).called(1);
  });

  test('writeRefresh writes mm_refresh_token', () async {
    when(() => storage.write(key: 'mm_refresh_token', value: 'r2'))
        .thenAnswer((_) async {});
    await store.writeRefresh('r2');
    verify(() => storage.write(key: 'mm_refresh_token', value: 'r2'))
        .called(1);
  });

  test('clear deletes mm_refresh_token', () async {
    when(() => storage.delete(key: 'mm_refresh_token'))
        .thenAnswer((_) async {});
    await store.clear();
    verify(() => storage.delete(key: 'mm_refresh_token')).called(1);
  });
}
