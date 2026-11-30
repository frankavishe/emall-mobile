// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  role: $enumDecode(
    _$UserRoleEnumMap,
    json['role'],
    unknownValue: UserRole.unknown,
  ),
  roles:
      (json['roles'] as List<dynamic>?)
          ?.map(
            (e) => $enumDecode(
              _$UserRoleEnumMap,
              e,
              unknownValue: UserRole.unknown,
            ),
          )
          .toList() ??
      const <UserRole>[],
  isEmailVerified: json['is_email_verified'] as bool? ?? false,
  shops:
      (json['shops'] as List<dynamic>?)
          ?.map((e) => ShopSummary.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShopSummary>[],
  dateJoined: DateTime.parse(json['date_joined'] as String),
  lastLogin: json['last_login'] == null
      ? null
      : DateTime.parse(json['last_login'] as String),
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'avatar_url': instance.avatarUrl,
      'role': _$UserRoleEnumMap[instance.role]!,
      'roles': instance.roles.map((e) => _$UserRoleEnumMap[e]!).toList(),
      'is_email_verified': instance.isEmailVerified,
      'shops': instance.shops.map((e) => e.toJson()).toList(),
      'date_joined': instance.dateJoined.toIso8601String(),
      'last_login': instance.lastLogin?.toIso8601String(),
    };

const _$UserRoleEnumMap = {
  UserRole.customer: 'CUSTOMER',
  UserRole.vendor: 'VENDOR',
  UserRole.rider: 'RIDER',
  UserRole.administrator: 'ADMINISTRATOR',
  UserRole.unknown: 'unknown',
};
