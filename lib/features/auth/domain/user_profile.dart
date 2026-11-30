import 'package:freezed_annotation/freezed_annotation.dart';

import 'shop_summary.dart';
import 'user_role.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Mirrors the backend `UserProfileSerializer` plus vendor `shops`.
/// `admin_role`, `admin_role_label` and `permissions` are ignored: admins are
/// blocked from the app.
@freezed
abstract class UserProfile with _$UserProfile {
  const UserProfile._();

  const factory UserProfile({
    required int id,
    required String name,
    required String email,
    String? phone,
    String? avatarUrl,
    @JsonKey(unknownEnumValue: UserRole.unknown) required UserRole role,
    @JsonKey(unknownEnumValue: UserRole.unknown)
    @Default(<UserRole>[])
    List<UserRole> roles,
    @Default(false) bool isEmailVerified,
    @Default(<ShopSummary>[]) List<ShopSummary> shops,
    required DateTime dateJoined,
    DateTime? lastLogin,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  /// `roles` is the routing source; fall back to `role` if it's empty.
  List<UserRole> get effectiveRoles => roles.isEmpty ? [role] : roles;

  bool get isVendor => effectiveRoles.contains(UserRole.vendor);
  bool get isRider => effectiveRoles.contains(UserRole.rider);
  bool get isAdmin => effectiveRoles.contains(UserRole.administrator);

  /// True when no role is one this app knows how to route.
  bool get hasNoKnownRole =>
      effectiveRoles.every((r) => r == UserRole.unknown);

  /// Up to two initials for the avatar placeholder.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p.characters.first.toUpperCase());
    final out = letters.join();
    if (out.isNotEmpty) return out;
    return email.isNotEmpty ? email[0].toUpperCase() : '?';
  }
}

extension on String {
  /// Grapheme-safe enough for initials without pulling in `characters`.
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
