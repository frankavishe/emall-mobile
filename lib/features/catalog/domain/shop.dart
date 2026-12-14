import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/user_role.dart' show BusinessType;

export '../../auth/domain/user_role.dart' show BusinessType;

part 'shop.freezed.dart';

/// Up to two initials from a shop name, for when there is no logo.
String shopInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words
      .take(2)
      .map((w) => String.fromCharCode(w.runes.first).toUpperCase())
      .join();
}

/// The shop embedded in a product detail (data-model.md "Shop"). The
/// repository maps an unknown business type to [BusinessType.goods].
@freezed
abstract class ShopRef with _$ShopRef {
  const ShopRef._();
  const factory ShopRef({
    required int id,
    required String name,
    @Default(BusinessType.goods) BusinessType businessType,
    String? logoUrl,
    Color? primaryColor,
    Color? accentColor,
  }) = _ShopRef;

  String get initials => shopInitials(name);
}

/// A shop's public profile, from `GET catalog/shops/{id}`.
@freezed
abstract class ShopProfile with _$ShopProfile {
  const ShopProfile._();
  const factory ShopProfile({
    required int id,
    required String name,
    @Default(BusinessType.goods) BusinessType businessType,
    String? logoUrl,
    Color? primaryColor,
    Color? accentColor,
    @Default('') String description,
  }) = _ShopProfile;

  String get initials => shopInitials(name);
}

/// A shop in the public shop list, with its listing counts. Not the same
/// as the vendor's own `ShopSummary` in `features/auth/domain`.
@freezed
abstract class ShopSummary with _$ShopSummary {
  const ShopSummary._();
  const factory ShopSummary({
    required int id,
    required String name,
    @Default(BusinessType.goods) BusinessType businessType,
    String? logoUrl,
    Color? primaryColor,
    Color? accentColor,
    @Default('') String description,
    @Default(0) int productCount,
    @Default(0) int serviceCount,
  }) = _ShopSummary;

  String get initials => shopInitials(name);
}
