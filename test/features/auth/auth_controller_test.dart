import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/network/api_client.dart';
import 'package:mangimall_mobile/core/network/api_exception.dart';
import 'package:mangimall_mobile/core/storage/token_store.dart';
import 'package:mangimall_mobile/features/auth/data/auth_repository.dart';
import 'package:mangimall_mobile/features/auth/domain/app_mode.dart';
import 'package:mangimall_mobile/features/auth/domain/auth_state.dart';
import 'package:mangimall_mobile/features/auth/domain/user_role.dart';
import 'package:mangimall_mobile/features/auth/presentation/app_mode_provider.dart';
import 'package:mangimall_mobile/features/auth/presentation/auth_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/auth_fixtures.dart';

class MockTokenStore extends Mock implements TokenStore {}

void main() {
  late MockAuthRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.logout()).thenAnswer((_) async {});
    when(() => repo.clearSession()).thenAnswer((_) async {});
    final store = MockTokenStore();
    when(store.clear).thenAnswer((_) async {});
    when(store.readRefresh).thenAnswer((_) async => null);
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        tokenStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<AuthState> restored() => container.read(authControllerProvider.future);
  AuthController controller() =>
      container.read(authControllerProvider.notifier);
  AuthState current() => container.read(authControllerProvider).requireValue;

  group('restore', () {
    test('no stored token gives unauthenticated(none)', () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => null);
      expect(await restored(), const AuthState.unauthenticated());
    });

    test('refresh + me OK gives authenticated', () async {
      final user = userWith([UserRole.customer]);
      when(() => repo.restoreSession()).thenAnswer((_) async => user);
      expect(await restored(), AuthState.authenticated(user));
    });

    test('network error gives offlineRestore and keeps the token', () async {
      when(() => repo.restoreSession())
          .thenThrow(apiError(ApiErrorKind.network));
      expect(await restored(), const AuthState.offlineRestore());
      verifyNever(() => repo.clearSession());
    });

    test('401 gives unauthenticated(sessionEnded) and wipes', () async {
      when(() => repo.restoreSession())
          .thenThrow(apiError(ApiErrorKind.unauthorized, status: 401));
      expect(
        await restored(),
        const AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
      );
      verify(() => repo.clearSession()).called(1);
    });

    test('retryRestore after offline reaches authenticated', () async {
      final user = userWith([UserRole.customer]);
      var calls = 0;
      when(() => repo.restoreSession()).thenAnswer((_) async {
        if (calls++ == 0) throw apiError(ApiErrorKind.timeout);
        return user;
      });
      expect(await restored(), const AuthState.offlineRestore());
      await controller().retryRestore();
      expect(current(), AuthState.authenticated(user));
    });

    test('a restored admin is blocked', () async {
      when(() => repo.restoreSession())
          .thenAnswer((_) async => userWith([UserRole.administrator]));
      expect(await restored(), const AuthState.adminBlocked());
      verify(() => repo.logout()).called(1);
    });
  });

  group('login', () {
    setUp(() {
      when(() => repo.restoreSession()).thenAnswer((_) async => null);
    });

    void stubLogin(Object result) {
      final stub = when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
      if (result is Exception) {
        stub.thenThrow(result);
      } else {
        stub.thenAnswer((_) async => userWith(result as List<UserRole>));
      }
    }

    test('customer login gives authenticated', () async {
      await restored();
      stubLogin([UserRole.customer]);
      await controller().login(' ama@example.com ', 'pw');
      expect(current(), isA<AuthAuthenticated>());
      verify(() => repo.login(email: 'ama@example.com', password: 'pw'))
          .called(1);
    });

    test('admin roles give adminBlocked and call logout (wipe)', () async {
      await restored();
      stubLogin([UserRole.administrator]);
      await controller().login('a@b.co', 'pw');
      expect(current(), const AuthState.adminBlocked());
      verify(() => repo.logout()).called(1);
    });

    test('401 throws "Invalid email or password."', () async {
      await restored();
      stubLogin(apiError(
        ApiErrorKind.unauthorized,
        status: 401,
        message: 'No active account found with the given credentials',
      ));
      await expectLater(
        controller().login('a@b.co', 'bad'),
        throwsA(isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Invalid email or password.',
        )),
      );
      expect(current(), const AuthState.unauthenticated());
    });

    test('403 surfaces the blocked detail', () async {
      await restored();
      stubLogin(apiError(
        ApiErrorKind.forbidden,
        status: 403,
        message: 'This account has been deactivated.',
      ));
      await expectLater(
        controller().login('a@b.co', 'pw'),
        throwsA(isA<ApiException>().having(
          (e) => e.message,
          'message',
          'This account has been deactivated.',
        )),
      );
    });

    test('vendor sign-in resets the mode to seller', () async {
      await restored();
      container.read(appModeProvider.notifier).set(AppMode.shopper);
      stubLogin([UserRole.customer, UserRole.vendor]);
      await controller().login('a@b.co', 'pw');
      expect(container.read(appModeProvider), AppMode.seller);
    });
  });

  test('refreshUser blocks a user who became an admin', () async {
    when(() => repo.restoreSession())
        .thenAnswer((_) async => userWith([UserRole.customer]));
    await restored();
    when(() => repo.me())
        .thenAnswer((_) async => userWith([UserRole.administrator]));
    await controller().refreshUser();
    expect(current(), const AuthState.adminBlocked());
  });

  test('backToSignIn gives unauthenticated(none)', () async {
    when(() => repo.restoreSession())
        .thenAnswer((_) async => userWith([UserRole.administrator]));
    await restored();
    controller().backToSignIn();
    expect(current(), const AuthState.unauthenticated());
  });

  group('continueAsGuest (002)', () {
    test('drops the sessionEnded reason', () async {
      when(() => repo.restoreSession())
          .thenAnswer((_) async => userWith([UserRole.customer]));
      await restored();
      await controller().sessionEnded();
      controller().continueAsGuest();
      expect(current(), const AuthState.unauthenticated());
    });

    test('is ignored while signed in', () async {
      when(() => repo.restoreSession())
          .thenAnswer((_) async => userWith([UserRole.customer]));
      await restored();
      controller().continueAsGuest();
      expect(current(), isA<AuthAuthenticated>());
    });
  });

  group('session end / sign out (US2)', () {
    setUp(() {
      when(() => repo.restoreSession())
          .thenAnswer((_) async => userWith([UserRole.customer]));
    });

    test('onSessionEnded from the interceptor gives sessionEnded and wipes',
        () async {
      await restored();
      container.read(authInterceptorProvider).onSessionEnded!();
      await pumpEventQueue();
      expect(
        current(),
        const AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
      );
      verify(() => repo.clearSession()).called(1);
    });

    test('sessionEnded while signed out changes nothing', () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => null);
      await restored();
      await controller().sessionEnded();
      expect(current(), const AuthState.unauthenticated());
      verifyNever(() => repo.clearSession());
    });

    test('signOut calls logout and gives unauthenticated(signedOut)',
        () async {
      await restored();
      await controller().signOut();
      verify(() => repo.logout()).called(1);
      expect(
        current(),
        const AuthState.unauthenticated(reason: UnauthReason.signedOut),
      );
    });
  
    group('sign-out hooks (002 FR-015)', () {
      late List<String> ran;

      setUp(() {
        ran = [];
        container.read(signOutHooksProvider)
          ..add(() async => ran.add('first'))
          ..add(() async => throw StateError('broken hook'))
          ..add(() async => ran.add('last'));
      });

      test('run on signOut, even past a failing hook', () async {
        await restored();
        await controller().signOut();
        expect(ran, ['first', 'last']);
        expect(
          current(),
          const AuthState.unauthenticated(reason: UnauthReason.signedOut),
        );
      });

      test('run when the session ends', () async {
        await restored();
        await controller().sessionEnded();
        expect(ran, ['first', 'last']);
        expect(
          current(),
          const AuthState.unauthenticated(reason: UnauthReason.sessionEnded),
        );
      });

      test('do not run when sessionEnded is ignored while signed out',
          () async {
        when(() => repo.restoreSession()).thenAnswer((_) async => null);
        await restored();
        await controller().sessionEnded();
        expect(ran, isEmpty);
      });
    });
  });
}
