import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_role.dart';

part 'shop_summary.freezed.dart';
part 'shop_summary.g.dart';

/// A vendor's shop, from `GET vendor/shops` (with `statusReason`) or the
/// brief list in `GET auth/me` (without it).
@freezed
abstract class ShopSummary with _$ShopSummary {
  const factory ShopSummary({
    required int id,
    required String name,
    @JsonKey(unknownEnumValue: ShopStatus.unknown) required ShopStatus status,
    String? statusReason,
    @JsonKey(unknownEnumValue: BusinessType.unknown)
    @Default(BusinessType.goods)
    BusinessType businessType,
    String? logoUrl,
  }) = _ShopSummary;

  factory ShopSummary.fromJson(Map<String, dynamic> json) =>
      _$ShopSummaryFromJson(json);
}
