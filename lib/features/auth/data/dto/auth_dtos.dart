import 'package:json_annotation/json_annotation.dart';

import '../../domain/shop_summary.dart';
import '../../domain/user_profile.dart';
import '../../domain/user_role.dart';

part 'auth_dtos.g.dart';

@JsonSerializable(createFactory: false)
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

@JsonSerializable(createFactory: false)
class RegisterCustomerRequest {
  const RegisterCustomerRequest({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$RegisterCustomerRequestToJson(this);
}

@JsonSerializable(createFactory: false)
class RegisterVendorRequest {
  const RegisterVendorRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.shopName,
    this.businessType = BusinessType.goods,
  });

  final String name;
  final String email;
  final String password;
  final String shopName;
  final BusinessType businessType;

  Map<String, dynamic> toJson() => _$RegisterVendorRequestToJson(this);
}

/// Mobile-mode token response: login/register return all fields;
/// `auth/refresh` returns only `access` and `refresh`.
@JsonSerializable(createToJson: false)
class TokenResponse {
  const TokenResponse({
    required this.access,
    this.refresh,
    this.user,
    this.shops,
  });

  final String access;

  /// Always present in mobile mode; null means the backend isn't in mobile
  /// mode (missing `X-Client: mobile` or spec 009 not deployed).
  final String? refresh;
  final UserProfile? user;
  final List<ShopSummary>? shops;

  factory TokenResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseFromJson(json);
}
