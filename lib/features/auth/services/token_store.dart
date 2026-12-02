import 'dart:convert';

import 'package:core_package/core_package.dart';

import '../models/auth_session.dart';
import '../models/user_model.dart';

/// Reads and writes the session (tokens and the cached user) in secure
/// storage. Shared by the auth service, the Dio auth interceptor and the
/// token refresher, so they always agree on where the tokens live.
class TokenStore {
  /// Creates a [TokenStore].
  TokenStore(SecureStorageService storage) : _storage = storage;

  final SecureStorageService _storage;

  static const _accessKey = 'auth_token';
  static const _refreshKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';

  /// The current access token, if signed in.
  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  /// The current refresh token, if the backend issued one.
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  /// The cached user, or `null` if none is stored or it is unreadable.
  Future<UserModel?> readUser() async {
    try {
      final raw = await _storage.read(key: _userKey);
      if (raw == null) return null;
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (error) {
      AppLogger.error('Failed to read cached user', error: error);
      return null;
    }
  }

  /// Stores a full login result, replacing any previous session.
  Future<void> saveSession(AuthSession session) async {
    await _storage.write(key: _accessKey, value: session.accessToken);
    final refresh = session.refreshToken;
    if (refresh == null) {
      await _storage.delete(key: _refreshKey);
    } else {
      await _storage.write(key: _refreshKey, value: refresh);
    }
    await _storage.write(
        key: _userKey, value: jsonEncode(session.user.toJson()));
  }

  /// Stores a refreshed access token. The existing refresh token is kept
  /// unless the server rotated it (a new [refreshToken] is passed).
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
  }

  /// Removes the whole session (used by logout and account deletion).
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userKey);
  }
}
