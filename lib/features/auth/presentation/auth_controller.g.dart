// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(signOutHooks)
final signOutHooksProvider = SignOutHooksProvider._();

final class SignOutHooksProvider
    extends
        $FunctionalProvider<
          List<SignOutHook>,
          List<SignOutHook>,
          List<SignOutHook>
        >
    with $Provider<List<SignOutHook>> {
  SignOutHooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signOutHooksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signOutHooksHash();

  @$internal
  @override
  $ProviderElement<List<SignOutHook>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SignOutHook> create(Ref ref) {
    return signOutHooks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SignOutHook> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SignOutHook>>(value),
    );
  }
}

String _$signOutHooksHash() => r'635bc8b7a5b0914f421f01547e995c2363c5008b';

/// Single source of truth for the session (research R11). The transitions
/// follow data-model.md "AuthState".

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Single source of truth for the session (research R11). The transitions
/// follow data-model.md "AuthState".
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthState> {
  /// Single source of truth for the session (research R11). The transitions
  /// follow data-model.md "AuthState".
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

String _$authControllerHash() => r'4e590cad2b437d3831fa2d99e0725179aa64f327';

/// Single source of truth for the session (research R11). The transitions
/// follow data-model.md "AuthState".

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
