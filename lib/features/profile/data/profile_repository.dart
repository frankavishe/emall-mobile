import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/domain/user_profile.dart';
import '../../auth/presentation/auth_controller.dart';

part 'profile_repository.g.dart';

/// Profile edits (contracts endpoints 7–9). Every call returns the full
/// user (with vendor shops), which is handed to [_onUpdated] so the whole
/// app shows the change. Failures throw [ApiException].
class ProfileRepository {
  ProfileRepository(this._dio, this._onUpdated);

  final Dio _dio;
  final void Function(UserProfile user) _onUpdated;

  /// 7: `PATCH auth/me`. A blank phone clears it.
  Future<UserProfile> updateProfile({
    required String name,
    String? phone,
  }) =>
      _send(() => _dio.patch<dynamic>(
            'auth/me',
            data: {'name': name.trim(), 'phone': phone?.trim() ?? ''},
          ));

  /// 8: `PUT auth/me/avatar` with the image as multipart field `avatar`.
  Future<UserProfile> uploadAvatar(String path) async {
    final name = path.split(RegExp(r'[/\\]')).last;
    return _send(() async => _dio.put<dynamic>(
          'auth/me/avatar',
          data: FormData.fromMap({
            'avatar': await MultipartFile.fromFile(path, filename: name),
          }),
        ));
  }

  /// 9: `DELETE auth/me/avatar`.
  Future<UserProfile> removeAvatar() =>
      _send(() => _dio.delete<dynamic>('auth/me/avatar'));

  Future<UserProfile> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    final UserProfile user;
    try {
      final r = await request();
      user = UserProfile.fromJson((r.data as Map).cast<String, dynamic>());
    } catch (e) {
      throw ApiException.from(e);
    }
    _onUpdated(user);
    return user;
  }
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => ProfileRepository(
      ref.watch(apiClientProvider),
      (user) => ref.read(authControllerProvider.notifier).updateUser(user),
    );
