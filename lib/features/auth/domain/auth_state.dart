import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_profile.dart';

part 'auth_state.freezed.dart';

enum UnauthReason { none, sessionEnded, passwordReset, signedOut }

/// The app's session state, owned by the auth controller (data-model.md).
@freezed
sealed class AuthState with _$AuthState {
  /// Splash: restoring the session.
  const factory AuthState.unknown() = AuthUnknown;

  /// A token is stored but the server can't be reached; offer Retry.
  const factory AuthState.offlineRestore() = AuthOfflineRestore;

  const factory AuthState.unauthenticated({
    @Default(UnauthReason.none) UnauthReason reason,
    String? prefillEmail,
  }) = AuthUnauthenticated;

  const factory AuthState.authenticated(UserProfile user) = AuthAuthenticated;

  /// An administrator signed in; the session was wiped.
  const factory AuthState.adminBlocked() = AuthAdminBlocked;
}
