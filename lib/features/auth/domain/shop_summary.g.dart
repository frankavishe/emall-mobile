// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShopSummary _$ShopSummaryFromJson(Map<String, dynamic> json) => _ShopSummary(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  status: $enumDecode(
    _$ShopStatusEnumMap,
    json['status'],
    unknownValue: ShopStatus.unknown,
  ),
  statusReason: json['status_reason'] as String?,
  businessType:
      $enumDecodeNullable(
        _$BusinessTypeEnumMap,
        json['business_type'],
        unknownValue: BusinessType.unknown,
      ) ??
      BusinessType.goods,
  logoUrl: json['logo_url'] as String?,
);

Map<String, dynamic> _$ShopSummaryToJson(_ShopSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': _$ShopStatusEnumMap[instance.status]!,
      'status_reason': instance.statusReason,
      'business_type': _$BusinessTypeEnumMap[instance.businessType]!,
      'logo_url': instance.logoUrl,
    };

const _$ShopStatusEnumMap = {
  ShopStatus.pending: 'PENDING',
  ShopStatus.approved: 'APPROVED',
  ShopStatus.rejected: 'REJECTED',
  ShopStatus.unknown: 'unknown',
};

const _$BusinessTypeEnumMap = {
  BusinessType.goods: 'GOODS',
  BusinessType.services: 'SERVICES',
  BusinessType.unknown: 'unknown',
};
