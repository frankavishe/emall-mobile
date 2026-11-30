import 'package:json_annotation/json_annotation.dart';

/// Server roles. `roles` is the routing source; vendors are stored as
/// CUSTOMER with `roles = [CUSTOMER, VENDOR]`.
@JsonEnum(alwaysCreate: true)
enum UserRole {
  @JsonValue('CUSTOMER')
  customer,
  @JsonValue('VENDOR')
  vendor,
  @JsonValue('RIDER')
  rider,
  @JsonValue('ADMINISTRATOR')
  administrator,

  /// Any value this app version doesn't know.
  unknown,
}

enum ShopStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('APPROVED')
  approved,
  @JsonValue('REJECTED')
  rejected,
  unknown,
}

enum BusinessType {
  @JsonValue('GOODS')
  goods,
  @JsonValue('SERVICES')
  services,
  unknown,
}
