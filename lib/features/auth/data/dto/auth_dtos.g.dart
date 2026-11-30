// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{'email': instance.email, 'password': instance.password};

Map<String, dynamic> _$RegisterCustomerRequestToJson(
  RegisterCustomerRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'email': instance.email,
  'password': instance.password,
};

Map<String, dynamic> _$RegisterVendorRequestToJson(
  RegisterVendorRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'email': instance.email,
  'password': instance.password,
  'shop_name': instance.shopName,
  'business_type': _$BusinessTypeEnumMap[instance.businessType]!,
};

const _$BusinessTypeEnumMap = {
  BusinessType.goods: 'GOODS',
  BusinessType.services: 'SERVICES',
  BusinessType.unknown: 'unknown',
};

TokenResponse _$TokenResponseFromJson(Map<String, dynamic> json) =>
    TokenResponse(
      access: json['access'] as String,
      refresh: json['refresh'] as String?,
      user: json['user'] == null
          ? null
          : UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      shops: (json['shops'] as List<dynamic>?)
          ?.map((e) => ShopSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
