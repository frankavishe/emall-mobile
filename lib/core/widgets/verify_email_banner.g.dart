// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_banner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user hid the verify banner. In memory only, so the banner
/// returns on every launch until the email is verified (FR-023).

@ProviderFor(VerifyBannerDismissed)
final verifyBannerDismissedProvider = VerifyBannerDismissedProvider._();

/// Whether the user hid the verify banner. In memory only, so the banner
/// returns on every launch until the email is verified (FR-023).
final class VerifyBannerDismissedProvider
    extends $NotifierProvider<VerifyBannerDismissed, bool> {
  /// Whether the user hid the verify banner. In memory only, so the banner
  /// returns on every launch until the email is verified (FR-023).
  VerifyBannerDismissedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verifyBannerDismissedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verifyBannerDismissedHash();

  @$internal
  @override
  VerifyBannerDismissed create() => VerifyBannerDismissed();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$verifyBannerDismissedHash() =>
    r'9faeb8db98a61653ef0521812e1fab84d780add7';

/// Whether the user hid the verify banner. In memory only, so the banner
/// returns on every launch until the email is verified (FR-023).

abstract class _$VerifyBannerDismissed extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
