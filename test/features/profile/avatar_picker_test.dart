import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_profile.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mangimall_mobile/features/profile/data/profile_repository.dart';
import 'package:mangimall_mobile/features/profile/presentation/avatar_picker.dart';
import 'package:mangimall_mobile/features/profile/presentation/edit_profile_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/auth_fixtures.dart';

class SignedInController extends AuthController {
  SignedInController(this.user);

  final UserProfile user;

  @override
  Future<AuthState> build() async => AuthState.authenticated(user);
}

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockAvatarPicker extends Mock implements AvatarPicker {}

/// T073: avatar sheet, permission denial and upload failure (FR-034/035).
void main() {
  late MockProfileRepository profile;
  late MockAvatarPicker picker;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(ImageSource.gallery));

  setUp(() {
    profile = MockProfileRepository();
    picker = MockAvatarPicker();
  });

  Future<void> pump(WidgetTester tester, UserProfile user) async {
    container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(() => SignedInController(user)),
      profileRepositoryProvider.overrideWithValue(profile),
      avatarPickerProvider.overrideWithValue(picker),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: EditProfileScreen()),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
  }

  final noPhoto = userWith([UserRole.customer], name: 'Ama Mensah');

  testWidgets('the sheet hides Remove when there is no photo',
      (tester) async {
    await pump(tester, noPhoto);
    await openSheet(tester);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('the sheet offers Remove when there is a photo, and it calls '
      'the repository', (tester) async {
    when(() => profile.removeAvatar()).thenAnswer((_) async => noPhoto);
    await pump(
      tester,
      noPhoto.copyWith(avatarUrl: 'http://test/media/a.jpg'),
    );
    await openSheet(tester);
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();
    verify(() => profile.removeAvatar()).called(1);
  });

  testWidgets('a permission denial explains and offers Open settings',
      (tester) async {
    when(() => picker.pick(any()))
        .thenThrow(const AvatarPermissionDenied(ImageSource.camera));
    await pump(tester, noPhoto);
    await openSheet(tester);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    expect(find.text('Allow access to your camera'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Open settings'), findsOneWidget);
    verifyNever(() => profile.uploadAvatar(any()));
  });

  testWidgets('cancelling the picker uploads nothing', (tester) async {
    when(() => picker.pick(any())).thenAnswer((_) async => null);
    await pump(tester, noPhoto);
    await openSheet(tester);
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    verifyNever(() => profile.uploadAvatar(any()));
  });

  testWidgets('an upload failure keeps the old photo and offers Retry',
      (tester) async {
    when(() => picker.pick(any())).thenAnswer((_) async => '/tmp/p.jpg');
    var attempts = 0;
    when(() => profile.uploadAvatar(any())).thenAnswer((_) async {
      attempts++;
      throw const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 400,
        message: 'The photo must be 5MB or smaller.',
        fieldErrors: {
          'avatar': ['The photo must be 5MB or smaller.'],
        },
      );
    });
    await pump(tester, noPhoto);
    await openSheet(tester);
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(find.text('The photo must be 5MB or smaller.'), findsOneWidget);
    expect(find.byKey(const Key('avatarInitials')), findsOneWidget);
    final state =
        container.read(authControllerProvider).requireValue as AuthAuthenticated;
    expect(state.user.avatarUrl, isNull);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    verify(() => profile.uploadAvatar('/tmp/p.jpg')).called(2);
  });

  test('permission errors from image_picker are recognised', () {
    expect(
      AvatarPicker.isPermissionDenial(
        PlatformException(code: 'camera_access_denied'),
      ),
      isTrue,
    );
    expect(
      AvatarPicker.isPermissionDenial(
        PlatformException(code: 'photo_access_denied'),
      ),
      isTrue,
    );
    expect(
      AvatarPicker.isPermissionDenial(PlatformException(code: 'io_error')),
      isFalse,
    );
  });
}
