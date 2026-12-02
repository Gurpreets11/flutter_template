import 'package:flutter_template/core/constants/api_constants.dart';
import 'package:flutter_template/core/network/token_refresher.dart';
import 'package:flutter_template/features/auth/services/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_server.dart';
import 'helpers/fakes.dart';

void main() {
  late TokenStore tokens;

  setUp(() => tokens = TokenStore(InMemorySecureStorage()));

  TokenRefresher refresherFor(FakeServer server) =>
      TokenRefresher(dio: FakeServer.dioFor(server), tokens: tokens);

  test('stores the new access token and returns it', () async {
    await tokens.saveTokens(accessToken: 'old', refreshToken: 'refresh-1');
    final server = FakeServer(
      (_) => FakeServer.json(200, {'access_token': 'new'}),
    );

    final token = await refresherFor(server).refresh();

    expect(token, 'new');
    expect(await tokens.readAccessToken(), 'new');
    expect(await tokens.readRefreshToken(), 'refresh-1');
    expect(server.lastRequest.path, ApiConstants.refreshPath);
    expect(server.lastRequest.data, {'refresh_token': 'refresh-1'});
  });

  test('keeps a rotated refresh token', () async {
    await tokens.saveTokens(accessToken: 'old', refreshToken: 'refresh-1');
    final server = FakeServer(
      (_) => FakeServer.json(200, {
        'access_token': 'new',
        'refresh_token': 'refresh-2',
      }),
    );

    await refresherFor(server).refresh();

    expect(await tokens.readRefreshToken(), 'refresh-2');
  });

  test('returns null without calling the server when no refresh token',
      () async {
    await tokens.saveTokens(accessToken: 'old');
    final server = FakeServer((_) => FakeServer.json(200));

    expect(await refresherFor(server).refresh(), isNull);
    expect(server.requests, isEmpty);
  });

  test('returns null when the server rejects the refresh token', () async {
    await tokens.saveTokens(accessToken: 'old', refreshToken: 'refresh-1');
    final server = FakeServer(
      (_) => FakeServer.json(401, {'message': 'Refresh token expired.'}),
    );

    expect(await refresherFor(server).refresh(), isNull);
    expect(await tokens.readAccessToken(), 'old');
  });

  test('returns null for a response without an access token', () async {
    await tokens.saveTokens(accessToken: 'old', refreshToken: 'refresh-1');
    final server = FakeServer((_) => FakeServer.json(200, {'nope': true}));

    expect(await refresherFor(server).refresh(), isNull);
  });
}
