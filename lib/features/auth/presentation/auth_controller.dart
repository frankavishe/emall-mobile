import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../data/dto/auth_dtos.dart';
import '../domain/auth_state.dart';
import '../domain/user_profile.dart';
import '../domain/user_role.dart';
import 'app_mode_provider.dart';

part 'auth_controller.g.dart';

/// Device clean-up to run when the user signs out or the session ends, such
/// as clearing recent searches (002 FR-015). Other features add to the list
/// so auth needn't know about them.
typedef SignOutHook = Future<void> Function();

@Riverpod(keepAlive: true)
List<SignOutHook> signOutHooks(Ref ref) => [];

/// Single source of truth for the session (research R11). The transitions
/// follow data-model.md "AuthState".
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  static const invalidCredentialsMessage = 'Invalid email or password.';
  static const invalidCodeMessage = 'This code is invalid or has expired.';

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() => _restore();

  /// unknown -> unauthenticated | authenticated | adminBlocked |
  /// offlineRestore | unauthenticated(sessionEnded).
  Future<AuthState> _restore() async {
    try {
      final user = await _repo.restoreSession();
      if (user == null) return const AuthState.unauthenticated();
      return _signedIn(user);
    } on ApiException catch (e) {
      if (e.isOffline) return const AuthState.offlineRestore();
      if (e.kind == ApiErrorKind.unauthorized ||
          e.kind == ApiErrorKind.forbidden ||
          e.kind == ApiErrorKind.validation) {
        await _repo.clearSession();
        return const AuthState.unauthenticated(
          reason: UnauthReason.sessionEnded,
        );
      }
      // Server or unknown errors keep the stored token; offer Retry.
      return const AuthState.offlineRestore();
    }
  }

  /// Splash "Retry" from the offline-restore state.
  Future<void> retryRestore() async {
    state = const AsyncData(AuthState.unknown());
    state = AsyncData(await _restore());
  }

  /// Signs in with email and password. Throws [ApiException] for the screen
  /// to show; a 401 becomes the generic "Invalid email or password.".
  Future<void> login(String email, String password) async {
    final UserProfile user;
    try {
      user = await _repo.login(email: email.trim(), password: password);
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        throw ApiException(
          kind: e.kind,
          statusCode: e.statusCode,
          message: invalidCredentialsMessage,
        );
      }
      rethrow;
    }
    state = AsyncData(await _signedIn(user));
  }

  /// Creates a customer account and signs in (US3, FR-018/021). Throws
  /// [ApiException] (with field errors) for the screen to show.
  Future<void> registerCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await _repo.registerCustomer(
      name: name.trim(),
      email: email.trim(),
      password: password,
    );
    state = AsyncData(await _signedIn(user));
  }

  /// Registers a vendor (US4, FR-019) and signs in; vendors land in Seller
  /// mode. Returns true when an existing customer account gained the shop
  /// (HTTP 200) rather than a new account being created (201). Throws
  /// [ApiException] (with field errors) for the screen to show.
  Future<bool> registerVendor({
    required String name,
    required String email,
    required String password,
    required String shopName,
    BusinessType businessType = BusinessType.goods,
  }) async {
    final res = await _repo.registerVendor(RegisterVendorRequest(
      name: name.trim(),
      email: email.trim(),
      password: password,
      shopName: shopName.trim(),
      businessType: businessType,
    ));
    state = AsyncData(await _signedIn(res.user));
    return res.wasUpgrade;
  }

  /// Asks the server to email a new verification code (US5, FR-024).
  Future<void> requestVerification() => _repo.requestVerification();

  /// Confirms the signed-in user's email with [code] (US5, FR-025). A 400
  /// becomes the one generic "invalid or expired" message. On success the
  /// user is refetched so the verify banner disappears; if that refetch
  /// fails, the user is marked verified locally instead.
  Future<void> confirmVerification(String code) async {
    final current = state.value;
    if (current is! AuthAuthenticated) return;
    try {
      await _repo.confirmVerification(
        email: current.user.email,
        code: code.trim(),
      );
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.validation) {
        throw ApiException(
          kind: e.kind,
          statusCode: e.statusCode,
          message: invalidCodeMessage,
        );
      }
      rethrow;
    }
    try {
      await refreshUser();
    } on ApiException {
      final latest = state.value;
      final user = latest is AuthAuthenticated ? latest.user : current.user;
      state = AsyncData(
        AuthState.authenticated(user.copyWith(isEmailVerified: true)),
      );
    }
  }

  /// Replaces the signed-in user with a fresh copy from the server, e.g.
  /// after a profile edit (US7). Ignored while signed out; mode is kept.
  void updateUser(UserProfile user) {
    if (state.value is! AuthAuthenticated) return;
    state = AsyncData(AuthState.authenticated(user));
  }

  /// Refetches `auth/me` so the router re-evaluates roles. A 401 ends the
  /// session through the auth interceptor.
  Future<void> refreshUser() async {
    final user = await _repo.me();
    state = AsyncData(await _signedIn(user, resetMode: false));
  }

  /// Called by the auth interceptor when a refresh is refused (FR-015).
  /// The interceptor has already wiped the store; clearing again is
  /// idempotent. Ignored while signed out or while a restore is running
  /// (the restore handles its own 401).
  Future<void> sessionEnded() async {
    final current = state.value;
    if (current == null ||
        current is AuthUnauthenticated ||
        current is AuthUnknown) {
      return;
    }
    await _repo.clearSession();
    await _runSignOutHooks();
    state = const AsyncData(
      AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
    );
  }

  /// Signs out on the server (best effort) and always wipes the device,
  /// even when offline (US2-5/6).
  Future<void> signOut() async {
    await _repo.logout();
    await _runSignOutHooks();
    state = const AsyncData(
      AuthState.unauthenticated(reason: UnauthReason.signedOut),
    );
  }

  /// Runs every [SignOutHook]; a failing hook never blocks signing out.
  Future<void> _runSignOutHooks() async {
    for (final hook in List.of(ref.read(signOutHooksProvider))) {
      try {
        await hook();
      } catch (_) {
        // Best effort: the session is already gone.
      }
    }
  }

  /// "Back to sign in" from the admin-blocked screen.
  void backToSignIn() => state = const AsyncData(AuthState.unauthenticated());

  /// "Browse without signing in" (002 navigation rule 3): drops the
  /// session-ended or password-reset reason so the guest rules apply.
  /// Ignored while signed in.
  void continueAsGuest() {
    final current = state.value;
    if (current is AuthAuthenticated) return;
    state = const AsyncData(AuthState.unauthenticated());
  }

  /// Admins are blocked (server logout + wipe); vendors start in Seller mode.
  Future<AuthState> _signedIn(UserProfile user, {bool resetMode = true}) async {
    if (user.isAdmin) {
      await _repo.logout();
      return const AuthState.adminBlocked();
    }
    if (resetMode) ref.read(appModeProvider.notifier).reset();
    return AuthState.authenticated(user);
  }
}
