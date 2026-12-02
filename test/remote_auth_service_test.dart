import 'package:core_package/core_package.dart';
import 'package:flutter_template/core/constants/api_constants.dart';
import 'package:flutter_template/features/auth/models/user_model.dart';
import 'package:flutter_template/features/auth/services/remote_auth_service.dart';
import 'package:flutter_template/features/auth/services/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_server.dart';
import 'helpers/fakes.dart';

void main() {
  late InMemorySecureStorage storage;
  late TokenStore tokens;

  const loginBody = {
    'access_token': 'access-1',
    'refresh_token': 'refresh-1',
    'user': {'id': 7, 'name': 'Jane', 'email': 'jane@example.com'},
  };

  setUp(() {
    storage = InMemorySecureStorage();
    tokens = TokenStore(storage);
  });

  RemoteAuthService serviceFor(FakeServer server) => RemoteAuthService(
        api: FakeServer.clientFor(server),
        tokens: tokens,
      );

  /// Returns the failure from [result], failing the test on success.
  Failure failureOf(Result<Object?> result) => result.when(
        onSuccess: (_) => fail('expected a failure'),
        onFailure: (failure) => failure,
      );

  group('login', () {
    test('stores the session and returns the user', () async {
      final server = FakeServer((_) => FakeServer.json(200, loginBody));
      final service = serviceFor(server);

      final result = await service.login('jane@example.com', 'password1');

      final user = result.when(
        onSuccess: (user) => user,
        onFailure: (failure) => fail('unexpected failure: $failure'),
      );
      expect(
        user,
        const UserModel(id: '7', name: 'Jane', email: 'jane@example.com'),
      );
      expect(await tokens.readAccessToken(), 'access-1');
      expect(await tokens.readRefreshToken(), 'refresh-1');
      expect(await service.currentUser(), user);
      expect(server.lastRequest.path, ApiConstants.loginPath);
      expect(server.lastRequest.data, {
        'email': 'jane@example.com',
        'password': 'password1',
      });
    });

    test('shows the server message when credentials are wrong', () async {
      final server = FakeServer(
        (_) => FakeServer.json(401, {'message': 'Invalid email or password.'}),
      );

      final result = await serviceFor(server).login('a@b.co', 'password1');

      final failure = failureOf(result);
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Invalid email or password.');
      expect(await tokens.readAccessToken(), isNull);
    });

    test('fails cleanly on a malformed response', () async {
      final server = FakeServer((_) => FakeServer.json(200, {'oops': true}));

      final result = await serviceFor(server).login('a@b.co', 'password1');

      expect(failureOf(result), isA<Failure>());
      expect(await tokens.readAccessToken(), isNull);
    });

    test('a login without a refresh token clears the old one', () async {
      await tokens.saveTokens(accessToken: 'old', refreshToken: 'old-refresh');
      final server = FakeServer(
        (_) => FakeServer.json(200, {
          'access_token': 'access-2',
          'user': {'id': 'u', 'name': 'J', 'email': 'j@example.com'},
        }),
      );

      await serviceFor(server).login('j@example.com', 'password1');

      expect(await tokens.readAccessToken(), 'access-2');
      expect(await tokens.readRefreshToken(), isNull);
    });
  });

  group('currentUser', () {
    test('is null without a stored token', () async {
      final service = serviceFor(FakeServer((_) => FakeServer.json(200)));

      expect(await service.currentUser(), isNull);
    });

    test('returns the cached user while a token exists', () async {
      final server = FakeServer((_) => FakeServer.json(200, loginBody));
      final service = serviceFor(server);
      await service.login('jane@example.com', 'password1');

      expect(await service.currentUser(), isNotNull);
    });
  });

  group('signUp', () {
    test('posts the registration fields', () async {
      final server = FakeServer((_) => FakeServer.json(201));

      final result = await serviceFor(server).signUp(
        name: 'Jane',
        email: 'jane@example.com',
        password: 'password1',
      );

      expect(
          result.when(onSuccess: (_) => true, onFailure: (_) => false), isTrue);
      expect(server.lastRequest.path, ApiConstants.registerPath);
      expect(server.lastRequest.data, {
        'name': 'Jane',
        'email': 'jane@example.com',
        'password': 'password1',
      });
    });

    test('shows the server message for a duplicate email', () async {
      final server = FakeServer(
        (_) => FakeServer.json(409, {'message': 'Email already registered.'}),
      );

      final result = await serviceFor(server).signUp(
        name: 'Jane',
        email: 'jane@example.com',
        password: 'password1',
      );

      expect(failureOf(result).message, 'Email already registered.');
    });
  });

  test('sendPasswordReset posts the email', () async {
    final server = FakeServer((_) => FakeServer.json(200));

    await serviceFor(server).sendPasswordReset(email: 'jane@example.com');

    expect(server.lastRequest.path, ApiConstants.forgotPasswordPath);
    expect(server.lastRequest.data, {'email': 'jane@example.com'});
  });

  test('changePassword sends snake_case fields', () async {
    final server = FakeServer((_) => FakeServer.json(200));

    await serviceFor(server).changePassword(
      currentPassword: 'old-password1',
      newPassword: 'new-password1',
    );

    expect(server.lastRequest.path, ApiConstants.changePasswordPath);
    expect(server.lastRequest.data, {
      'current_password': 'old-password1',
      'new_password': 'new-password1',
    });
  });

  group('logout', () {
    test('clears the session', () async {
      final server = FakeServer((options) {
        return options.path == ApiConstants.loginPath
            ? FakeServer.json(200, loginBody)
            : FakeServer.json(204);
      });
      final service = serviceFor(server);
      await service.login('jane@example.com', 'password1');

      await service.logout();

      expect(await tokens.readAccessToken(), isNull);
      expect(await service.currentUser(), isNull);
      expect(server.lastRequest.path, ApiConstants.logoutPath);
    });

    test('signs out locally even when the server request fails', () async {
      final server = FakeServer((options) {
        return options.path == ApiConstants.loginPath
            ? FakeServer.json(200, loginBody)
            : FakeServer.json(500, {'message': 'boom'});
      });
      final service = serviceFor(server);
      await service.login('jane@example.com', 'password1');

      final result = await service.logout();

      expect(
          result.when(onSuccess: (_) => true, onFailure: (_) => false), isTrue);
      expect(await tokens.readAccessToken(), isNull);
    });
  });

  group('deleteAccount', () {
    test('clears the session when the server accepts', () async {
      final server = FakeServer((options) {
        return options.path == ApiConstants.loginPath
            ? FakeServer.json(200, loginBody)
            : FakeServer.json(204);
      });
      final service = serviceFor(server);
      await service.login('jane@example.com', 'password1');

      await service.deleteAccount();

      expect(server.lastRequest.method, 'DELETE');
      expect(server.lastRequest.path, ApiConstants.deleteAccountPath);
      expect(await tokens.readAccessToken(), isNull);
    });

    test('keeps the session when the server refuses', () async {
      final server = FakeServer((options) {
        return options.path == ApiConstants.loginPath
            ? FakeServer.json(200, loginBody)
            : FakeServer.json(403, {'message': 'Not allowed.'});
      });
      final service = serviceFor(server);
      await service.login('jane@example.com', 'password1');

      final result = await service.deleteAccount();

      expect(failureOf(result).message, 'Not allowed.');
      expect(await tokens.readAccessToken(), 'access-1');
    });
  });
}
