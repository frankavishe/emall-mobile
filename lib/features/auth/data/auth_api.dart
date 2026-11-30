import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/user_profile.dart';
import 'dto/auth_dtos.dart';

part 'auth_api.g.dart';

/// Thin wrapper over the auth endpoints in contracts/backend-auth-api.md
/// (numbers in comments). Paths have no trailing slash. Throws
/// [DioException]; the repository maps errors to `ApiException`.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Map<String, dynamic> _map(Response<dynamic> r) =>
      (r.data as Map).cast<String, dynamic>();

  String _detail(Response<dynamic> r) {
    final data = r.data;
    return data is Map ? (data['detail']?.toString() ?? '') : '';
  }

  /// 1
  Future<TokenResponse> login(LoginRequest body) async =>
      TokenResponse.fromJson(
        _map(await _dio.post<dynamic>('auth/login', data: body.toJson())),
      );

  /// 2
  Future<TokenResponse> registerCustomer(RegisterCustomerRequest body) async =>
      TokenResponse.fromJson(_map(
        await _dio.post<dynamic>('auth/register/customer', data: body.toJson()),
      ));

  /// 3. `wasUpgrade` is true on 200 (an existing customer gained a shop)
  /// and false on 201 (a new account).
  Future<({TokenResponse tokens, bool wasUpgrade})> registerVendor(
    RegisterVendorRequest body,
  ) async {
    final r =
        await _dio.post<dynamic>('auth/register/vendor', data: body.toJson());
    return (tokens: TokenResponse.fromJson(_map(r)), wasUpgrade: r.statusCode == 200);
  }

  /// 4
  Future<TokenResponse> refresh(String refreshToken) async =>
      TokenResponse.fromJson(_map(
        await _dio.post<dynamic>('auth/refresh', data: {'refresh': refreshToken}),
      ));

  /// 5
  Future<void> logout(String refreshToken) =>
      _dio.post<dynamic>('auth/logout', data: {'refresh': refreshToken});

  /// 6
  Future<UserProfile> me() async =>
      UserProfile.fromJson(_map(await _dio.get<dynamic>('auth/me')));

  /// 10
  Future<String> requestVerification() async =>
      _detail(await _dio.post<dynamic>('auth/verify-email/request'));

  /// 11
  Future<String> confirmVerification({
    required String email,
    required String code,
  }) async =>
      _detail(await _dio.post<dynamic>(
        'auth/verify-email/confirm',
        data: {'email': email, 'code': code},
      ));

  /// 12
  Future<String> requestPasswordReset(String email) async =>
      _detail(await _dio.post<dynamic>(
        'auth/password-reset/request',
        data: {'email': email},
      ));

  /// 13
  Future<String> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async =>
      _detail(await _dio.post<dynamic>(
        'auth/password-reset/confirm',
        data: {'email': email, 'code': code, 'new_password': newPassword},
      ));
}

@Riverpod(keepAlive: true)
AuthApi authApi(Ref ref) => AuthApi(ref.watch(apiClientProvider));
