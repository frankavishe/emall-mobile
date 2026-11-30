// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Single source of truth for the session (research R11).
///
/// Phase 2 stub: boots straight to "signed out" so the router and app shell
/// can be exercised. T039 replaces `build()` with session restore and adds
/// signIn / register / signOut / sessionEnded.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Single source of truth for the session (research R11).
///
/// Phase 2 stub: boots straight to "signed out" so the router and app shell
/// can be exercised. T039 replaces `build()` with session restore and adds
/// signIn / register / signOut / sessionEnded.
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthState> {
  /// Single source of truth for the session (research R11).
  ///
  /// Phase 2 stub: boots straight to "signed out" so the router and app shell
  /// can be exercised. T039 replaces `build()` with session restore and adds
  /// signIn / register / signOut / sessionEnded.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'1d973433ee52e1d89378c2be214f05064f9649f3';

/// Single source of truth for the session (research R11).
///
/// Phase 2 stub: boots straight to "signed out" so the router and app shell
/// can be exercised. T039 replaces `build()` with session restore and adds
/// signIn / register / signOut / sessionEnded.

abstract class _$AuthController extends $AsyncNotifier<AuthState> {
  FutureOr<AuthState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthState>, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthState>, AuthState>,
              AsyncValue<AuthState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
