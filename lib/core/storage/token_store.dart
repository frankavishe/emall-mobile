import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_store.g.dart';

/// Persists the refresh token in OS secure storage only (Keychain on iOS,
/// Keystore-wrapped AES-GCM on Android). The access token is never persisted.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              // v11 removed `encryptedSharedPreferences`; the default
              // AndroidOptions use Keystore-backed AES-GCM encryption.
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const refreshKey = 'mm_refresh_token';

  final FlutterSecureStorage _storage;

  Future<String?> readRefresh() => _storage.read(key: refreshKey);

  Future<void> writeRefresh(String token) =>
      _storage.write(key: refreshKey, value: token);

  Future<void> clear() => _storage.delete(key: refreshKey);
}

@Riverpod(keepAlive: true)
TokenStore tokenStore(Ref ref) => TokenStore();
