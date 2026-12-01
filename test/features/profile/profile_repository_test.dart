import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/profile/data/profile_repository.dart';

import '../../helpers/fake_adapter.dart';

Map<String, dynamic> meJson({
  String name = 'Ama Mensah',
  String? phone,
  String? avatarUrl,
}) =>
    {
      'id': 12,
      'name': name,
      'email': 'ama@example.com',
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': 'CUSTOMER',
      'roles': ['CUSTOMER', 'VENDOR'],
      'is_email_verified': true,
      'date_joined': '2026-11-30T08:00:00Z',
      'shops': [
        {'id': 3, 'name': "Ama's Shop", 'status': 'APPROVED'},
      ],
    };

/// T069: endpoints 7–9.
void main() {
  late FakeAdapter adapter;
  late List<UserProfile> updates;

  ProfileRepository repoReturning(FakeResponse response) {
    adapter = FakeAdapter((_) => response);
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api/'))
      ..httpClientAdapter = adapter;
    updates = [];
    return ProfileRepository(dio, updates.add);
  }

  test('PATCH auth/me sends trimmed name and phone', () async {
    final repo = repoReturning(
      FakeResponse(200, meJson(name: 'Ama M', phone: '+255712345678')),
    );
    final user =
        await repo.updateProfile(name: '  Ama M ', phone: ' +255712345678 ');

    final r = adapter.requests.single;
    expect(r.method, 'PATCH');
    expect(r.path, 'auth/me');
    expect(r.data, {'name': 'Ama M', 'phone': '+255712345678'});
    expect(user.name, 'Ama M');
    expect(updates.single, user);
    expect(user.shops, hasLength(1), reason: 'shops come back with the user');
  });

  test('a blank phone is sent as empty to clear it', () async {
    final repo = repoReturning(FakeResponse(200, meJson()));
    await repo.updateProfile(name: 'Ama', phone: '   ');
    expect(adapter.requests.single.data, {'name': 'Ama', 'phone': ''});
  });

  test('PUT auth/me/avatar sends the file as multipart field avatar',
      () async {
    final dir = Directory.systemTemp.createTempSync('avatar_test');
    addTearDown(() => _tryDelete(dir));
    final file = File('${dir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);

    final repo = repoReturning(FakeResponse(
      200,
      meJson(avatarUrl: 'http://test/media/avatars/photo.jpg'),
    ));
    final user = await repo.uploadAvatar(file.path);

    final r = adapter.requests.single;
    expect(r.method, 'PUT');
    expect(r.path, 'auth/me/avatar');
    final form = r.data as FormData;
    expect(form.files.single.key, 'avatar');
    expect(form.files.single.value.filename, 'photo.jpg');
    expect(user.avatarUrl, 'http://test/media/avatars/photo.jpg');
    expect(updates.single.avatarUrl, user.avatarUrl);
  });

  test('DELETE auth/me/avatar clears the photo', () async {
    final repo = repoReturning(FakeResponse(200, meJson()));
    final user = await repo.removeAvatar();
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, 'auth/me/avatar');
    expect(user.avatarUrl, isNull);
    expect(updates, hasLength(1));
  });

  test('a 400 avatar size error is surfaced and nothing is updated',
      () async {
    final dir = Directory.systemTemp.createTempSync('avatar_test');
    addTearDown(() => _tryDelete(dir));
    final file = File('${dir.path}/big.jpg')..writeAsBytesSync([1]);

    final repo = repoReturning(FakeResponse(400, {
      'avatar': ['The photo must be 5MB or smaller.'],
    }));
    await expectLater(
      repo.uploadAvatar(file.path),
      throwsA(isA<ApiException>().having(
        (e) => e.fieldError('avatar'),
        'avatar error',
        'The photo must be 5MB or smaller.',
      )),
    );
    expect(updates, isEmpty);
  });

  test('a name field error is surfaced', () async {
    final repo = repoReturning(FakeResponse(400, {
      'name': ['This field may not be blank.'],
    }));
    await expectLater(
      repo.updateProfile(name: 'x'),
      throwsA(isA<ApiException>().having(
        (e) => e.fieldError('name'),
        'name error',
        'This field may not be blank.',
      )),
    );
  });
}

/// The fake adapter never drains the multipart stream, so on Windows the
/// file can still be open here. The OS temp dir is cleaned up anyway.
void _tryDelete(Directory dir) {
  try {
    dir.deleteSync(recursive: true);
  } on FileSystemException {
    // Ignored: still locked by the unread upload stream.
  }
}
