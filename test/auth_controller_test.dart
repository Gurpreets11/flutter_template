import 'package:flutter_template/features/auth/providers/auth_controller.dart';
import 'package:flutter_template/features/auth/providers/auth_state.dart';
import 'package:flutter_template/features/auth/services/demo_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  late InMemorySecureStorage storage;
  late RecordingAnalytics analytics;
  late DemoAuthService service;
  late AuthController controller;

  AuthController newController() =>
      AuthController(authService: service, analytics: analytics);

  Future<void> signIn() async {
    await controller.login('jane@example.com', 'password1');
  }

  setUp(() async {
    storage = InMemorySecureStorage();
    analytics = RecordingAnalytics();
    service = DemoAuthService(storage: storage);
    controller = newController();
    await pumpEventQueue();
  });

  tearDown(() => controller.dispose());

  test('starts unauthenticated when there is no saved session', () {
    expect(controller.state.status, AuthStatus.unauthenticated);
    expect(controller.state.user, isNull);
  });

  test('login succeeds and stores the session', () async {
    await signIn();

    expect(controller.state.status, AuthStatus.authenticated);
    expect(controller.state.user?.email, 'jane@example.com');
    expect(controller.state.isLoading, isFalse);
    expect(await service.readToken(), isNotNull);
    expect(analytics.events, contains('login'));
    expect(analytics.userIds, contains('demo-user-1'));
  });

  test('login with a short password fails with a message', () async {
    await controller.login('jane@example.com', 'short');

    expect(controller.state.status, AuthStatus.unauthenticated);
    expect(controller.state.errorMessage, isNotNull);
    expect(await service.readToken(), isNull);
  });

  test('a saved session is restored by a new controller', () async {
    await signIn();

    final restored = newController();
    addTearDown(restored.dispose);
    await pumpEventQueue();

    expect(restored.state.status, AuthStatus.authenticated);
    expect(restored.state.user?.email, 'jane@example.com');
  });

  test('logout clears the session', () async {
    await signIn();
    await controller.logout();

    expect(controller.state.status, AuthStatus.unauthenticated);
    expect(await service.readToken(), isNull);
    expect(analytics.events, contains('logout'));
  });

  group('session expiry', () {
    test('expireSession signs out and flags the expiry', () async {
      await signIn();
      await controller.expireSession();

      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(controller.state.sessionExpired, isTrue);
      expect(await service.readToken(), isNull);
      expect(analytics.events, contains('session_expired'));
    });

    test('clearSessionExpired resets the flag', () async {
      await signIn();
      await controller.expireSession();
      controller.clearSessionExpired();

      expect(controller.state.sessionExpired, isFalse);
    });

    test('expireSession does nothing when signed out', () async {
      await controller.expireSession();

      expect(controller.state.sessionExpired, isFalse);
      expect(analytics.events, isNot(contains('session_expired')));
    });
  });

  group('token refresh', () {
    test('returns a new token while a refresh token is stored', () async {
      await signIn();
      final oldToken = await service.readToken();

      final newToken = await service.refreshToken();

      expect(newToken, isNotNull);
      expect(newToken, isNot(oldToken));
      expect(await service.readToken(), newToken);
    });

    test('returns null once the user is signed out', () async {
      await signIn();
      await controller.logout();

      expect(await service.refreshToken(), isNull);
    });
  });

  group('sign up and password reset', () {
    test('signUp rejects a short password', () async {
      final ok = await controller.signUp(
        name: 'Jane',
        email: 'jane@example.com',
        password: 'short',
      );

      expect(ok, isFalse);
      expect(controller.state.errorMessage, isNotNull);
    });

    test('signUp accepts a valid password', () async {
      final ok = await controller.signUp(
        name: 'Jane',
        email: 'jane@example.com',
        password: 'password1',
      );

      expect(ok, isTrue);
      expect(controller.state.errorMessage, isNull);
      expect(analytics.events, contains('sign_up'));
    });

    test('sendPasswordReset succeeds', () async {
      final ok = await controller.sendPasswordReset(email: 'jane@example.com');

      expect(ok, isTrue);
    });
  });

  test('deleteAccount signs the user out', () async {
    await signIn();
    final ok = await controller.deleteAccount();

    expect(ok, isTrue);
    expect(controller.state.status, AuthStatus.unauthenticated);
    expect(await service.readToken(), isNull);
    expect(analytics.events, contains('delete_account'));
  });
}
