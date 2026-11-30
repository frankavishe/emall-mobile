import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';

/// The sample from contracts/backend-auth-api.md.
Map<String, dynamic> sampleJson() => {
      'id': 12,
      'name': 'Ama',
      'email': 'ama@example.com',
      'phone': null,
      'avatar_url': null,
      'role': 'CUSTOMER',
      'roles': ['CUSTOMER', 'VENDOR'],
      'is_email_verified': false,
      'admin_role': null,
      'admin_role_label': null,
      'permissions': <String>[],
      'date_joined': '2026-11-30T08:00:00Z',
      'last_login': null,
      'shops': [
        {
          'id': 3,
          'name': "Ama's Shop",
          'status': 'PENDING',
          'business_type': 'GOODS',
          'logo_url': null,
        },
      ],
    };

void main() {
  test('parses the contract sample', () {
    final u = UserProfile.fromJson(sampleJson());
    expect(u.id, 12);
    expect(u.name, 'Ama');
    expect(u.email, 'ama@example.com');
    expect(u.role, UserRole.customer);
    expect(u.roles, [UserRole.customer, UserRole.vendor]);
    expect(u.isEmailVerified, isFalse);
    expect(u.dateJoined, DateTime.utc(2026, 11, 30, 8));
    expect(u.lastLogin, isNull);
    expect(u.shops.single.name, "Ama's Shop");
    expect(u.shops.single.status, ShopStatus.pending);
    expect(u.shops.single.businessType, BusinessType.goods);
    expect(u.shops.single.statusReason, isNull);
  });

  test('vendor roles give isVendor; not rider or admin', () {
    final u = UserProfile.fromJson(sampleJson());
    expect(u.isVendor, isTrue);
    expect(u.isRider, isFalse);
    expect(u.isAdmin, isFalse);
  });

  test('a missing shops key gives an empty list', () {
    final json = sampleJson()
      ..remove('shops')
      ..['roles'] = ['CUSTOMER'];
    final u = UserProfile.fromJson(json);
    expect(u.shops, isEmpty);
    expect(u.isVendor, isFalse);
  });

  test('an unknown role parses as unknown', () {
    final json = sampleJson()
      ..['role'] = 'SUPERHERO'
      ..['roles'] = ['SUPERHERO'];
    final u = UserProfile.fromJson(json);
    expect(u.role, UserRole.unknown);
    expect(u.roles, [UserRole.unknown]);
    expect(u.hasNoKnownRole, isTrue);
  });

  test('rider and admin flags', () {
    final rider = UserProfile.fromJson(
      sampleJson()
        ..['role'] = 'RIDER'
        ..['roles'] = ['RIDER'],
    );
    expect(rider.isRider, isTrue);
    final admin = UserProfile.fromJson(
      sampleJson()
        ..['role'] = 'ADMINISTRATOR'
        ..['roles'] = ['ADMINISTRATOR'],
    );
    expect(admin.isAdmin, isTrue);
  });

  test('initials', () {
    final u = UserProfile.fromJson(sampleJson()..['name'] = 'ama  kweku mensah');
    expect(u.initials, 'AK');
    expect(UserProfile.fromJson(sampleJson()).initials, 'A');
  });
}
