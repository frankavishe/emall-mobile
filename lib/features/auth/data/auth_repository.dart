import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/storage/token_store.dart';
import '../domain/user_profile.dart';
import 'auth_api.dart';
import 'dto/auth_dtos.dart';

part 'auth_repository.g.dart';

/// Session-aware auth operations. Every method throws [ApiException] on
/// failure. Method bodies are filled in by the user-story tasks (T038, T047,
/// T052, T058, T064, T067); the shared plumbing lives here.
class AuthRepository {
  AuthRepository({
    required this._api,
    required this._store,
    required this._tokens,
  });

  final AuthApi _api;
  final TokenStore _store;
  final AccessTokenHolder _tokens;

  /// US1 (T038): stored refresh -> `auth/refresh` -> `auth/me`.
  /// Returns null when no token is stored.
  Future<UserProfile?> restoreSession() async {
    final refresh = await _store.readRefresh();
    if (refresh == null) return null;
    final tokens = await guard(() => _api.refresh(refresh));
    final rotated = tokens.refresh;
    if (rotated != null) await _store.writeRefresh(rotated);
    _tokens.token = tokens.access;
    return me();
  }

  /// US1 (T038): endpoint 1.
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final res = await guard(
      () => _api.login(LoginRequest(email: email, password: password)),
    );
    await storeSession(res);
    return res.user ?? await me();
  }

  /// US3 (T052): endpoint 2.
  Future<UserProfile> registerCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await guard(
      () => _api.registerCustomer(
        RegisterCustomerRequest(name: name, email: email, password: password),
      ),
    );
    await storeSession(res);
    return res.user ?? await me();
  }

  /// US4 (T058): endpoint 3.
  /// `wasUpgrade` is true when an existing customer gained a shop (200).
  Future<({UserProfile user, bool wasUpgrade})> registerVendor(
    RegisterVendorRequest request,
  ) async {
    final res = await guard(() => _api.registerVendor(request));
    await storeSession(res.tokens);
    final user = res.tokens.user ?? await me();
    return (user: user, wasUpgrade: res.wasUpgrade);
  }

  /// US2 (T047): endpoint 5; always wipes the device.
  /// Best effort: server errors are ignored and the device is always wiped.
  Future<void> logout() async {
    try {
      final refresh = await _store.readRefresh();
      if (refresh != null) await _api.logout(refresh);
    } catch (_) {
      // Ignored: signing out must always succeed locally.
    } finally {
      await clearSession();
    }
  }

  /// Endpoint 6.
  Future<UserProfile> me() => guard(_api.me);

  /// US5 (T064): endpoint 10. Sends a new code; earlier codes stop working.
  Future<void> requestVerification() => guard(_api.requestVerification);

  /// US5 (T064): endpoint 11. "Email verified." and "Email already
  /// verified." are both 200 and both count as success (FR-025).
  Future<void> confirmVerification({
    required String email,
    required String code,
  }) =>
      guard(() => _api.confirmVerification(email: email, code: code));

  /// US6 (T067): endpoint 12. The server answers the same way whether or
  /// not the email is registered (FR-026).
  Future<void> requestPasswordReset(String email) =>
      guard(() => _api.requestPasswordReset(email.trim()));

  /// US6 (T067): endpoint 13. On success the server ends every session for
  /// the account, including on other devices.
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      guard(() => _api.confirmPasswordReset(
            email: email.trim(),
            code: code.trim(),
            newPassword: newPassword,
          ));

  // ---- shared plumbing ----

  /// Stores a token response: the refresh token in secure storage *first*,
  /// then the access token in memory.
  Future<void> storeSession(TokenResponse tokens) async {
    final refresh = tokens.refresh;
    if (refresh == null) {
      throw const ApiException(
        kind: ApiErrorKind.unknown,
        message: ApiException.genericMessage,
      );
    }
    await _store.writeRefresh(refresh);
    _tokens.token = tokens.access;
  }

  /// Forgets the session on this device.
  Future<void> clearSession() async {
    _tokens.clear();
    await _store.clear();
  }

  /// Runs [call] and rethrows any failure as an [ApiException].
  Future<T> guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepository(
      api: ref.watch(authApiProvider),
      store: ref.watch(tokenStoreProvider),
      tokens: ref.watch(accessTokenHolderProvider),
    );
