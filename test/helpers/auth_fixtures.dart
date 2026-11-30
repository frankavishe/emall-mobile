import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

UserProfile userWith(List<UserRole> roles, {String name = 'Ama'}) =>
    UserProfile(
      id: 1,
      name: name,
      email: 'ama@example.com',
      role: roles.first,
      roles: roles,
      dateJoined: DateTime.utc(2026, 11, 30),
    );

ApiException apiError(ApiErrorKind kind, {int? status, String? message}) =>
    ApiException(
      kind: kind,
      statusCode: status,
      message: message ?? ApiException.genericMessage,
    );
