import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/auth_state.dart';

part 'auth_controller.g.dart';

/// Single source of truth for the session (research R11).
///
/// Phase 2 stub: boots straight to "signed out" so the router and app shell
/// can be exercised. T039 replaces `build()` with session restore and adds
/// signIn / register / signOut / sessionEnded.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthState> build() async => const AuthState.unauthenticated();
}
