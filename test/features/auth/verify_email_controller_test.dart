import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/auth_fixtures.dart';

/// T064: confirm and resend in the controller.
void main() {
  late MockAuthRepository repo;
  late ProviderContainer container;
  final unverified = userWith([UserRole.customer]);

  setUp(() async {
    repo = MockAuthRepository();
    when(() => repo.restoreSession()).thenAnswer((_) async => unverified);
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    await container.read(authControllerProvider.future);
  });

  AuthController controller() =>
      container.read(authControllerProvider.notifier);
  AuthAuthenticated state() =>
      container.read(authControllerProvider).requireValue as AuthAuthenticated;

  test('confirm sends the signed-in email, then refetches me', () async {
    when(() => repo.confirmVerification(
          email: any(named: 'email'),
          code: any(named: 'code'),
        )).thenAnswer((_) async {});
    when(() => repo.me())
        .thenAnswer((_) async => unverified.copyWith(isEmailVerified: true));

    await controller().confirmVerification(' 123456 ');

    verify(() => repo.confirmVerification(
          email: 'ama@example.com',
          code: '123456',
        )).called(1);
    verify(() => repo.me()).called(1);
    expect(state().user.isEmailVerified, isTrue);
  });

  test('a 400 becomes the generic invalid-code message', () async {
    when(() => repo.confirmVerification(
          email: any(named: 'email'),
          code: any(named: 'code'),
        )).thenThrow(apiError(
      ApiErrorKind.validation,
      status: 400,
      message: 'Invalid code.',
    ));

    await expectLater(
      controller().confirmVerification('000000'),
      throwsA(isA<ApiException>().having(
        (e) => e.message,
        'message',
        AuthController.invalidCodeMessage,
      )),
    );
    expect(state().user.isEmailVerified, isFalse);
  });

  test('a 429 keeps the throttled message', () async {
    when(() => repo.confirmVerification(
          email: any(named: 'email'),
          code: any(named: 'code'),
        )).thenThrow(apiError(
      ApiErrorKind.throttled,
      status: 429,
      message: ApiException.throttledMessage,
    ));

    await expectLater(
      controller().confirmVerification('123456'),
      throwsA(isA<ApiException>().having(
        (e) => e.message,
        'message',
        ApiException.throttledMessage,
      )),
    );
  });

  test('a failed refetch still marks the user verified', () async {
    when(() => repo.confirmVerification(
          email: any(named: 'email'),
          code: any(named: 'code'),
        )).thenAnswer((_) async {});
    when(() => repo.me()).thenThrow(apiError(ApiErrorKind.network));

    await controller().confirmVerification('123456');
    expect(state().user.isEmailVerified, isTrue);
  });

  test('resend calls the repository', () async {
    when(() => repo.requestVerification()).thenAnswer((_) async {});
    await controller().requestVerification();
    verify(() => repo.requestVerification()).called(1);
  });
}
