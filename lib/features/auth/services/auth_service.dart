import 'dart:convert';

import 'package:core_package/core_package.dart';

import '../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

/// Authentication operations for this feature.
///
/// This starter implementation is intentionally a demo: login accepts
/// any valid email and a password of at least 8 characters. Replace the
/// simulated operations with your backend API calls when integrating
/// a real server.
class AuthService {
  AuthService({required SecureStorageService storage}) : _storage = storage;

  final SecureStorageService _storage;

  static const _tokenKey = 'auth_token';
  static const _refreshKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';

  Future<UserModel?> currentUser() async {
    try {
      final raw = await _storage.read(key: _userKey);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
      );
    } catch (error) {
      AppLogger.error('Failed to read cached user', error: error);
      return null;
    }
  }

  /// The current access token, used by `AuthInterceptor`.
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  /// Exchanges the stored refresh token for a new access token and saves
  /// it. Returns the new token, or `null` if refreshing failed (which
  /// signs the user out).
  ///
  /// Demo only: it issues a fake token. In a real app, POST the refresh
  /// token to your `/auth/refresh` endpoint using a separate `Dio`
  /// instance without the auth interceptors, then store the new tokens.
  Future<String?> refreshToken() async {
    try {
      final refresh = await _storage.read(key: _refreshKey);
      if (refresh == null) return null;
      final token = 'demo-token-${DateTime.now().millisecondsSinceEpoch}';
      await _storage.write(key: _tokenKey, value: token);
      return token;
    } catch (error) {
      AppLogger.error('Token refresh failed', error: error);
      return null;
    }
  }

  Future<Result<UserModel>> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (password.length < 8) {
      return const Result.failure(
        ValidationFailure('Password must be at least 8 characters.'),
      );
    }

    final user = UserModel(
      id: 'demo-user-1',
      name: email.split('@').first,
      email: email,
    );

    try {
      await _storage.write(key: _tokenKey, value: 'demo-token');
      await _storage.write(key: _refreshKey, value: 'demo-refresh-token');
      await _storage.write(
        key: _userKey,
        value: jsonEncode({
          'id': user.id,
          'name': user.name,
          'email': user.email,
        }),
      );
      return Result.success(user);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  Future<Result<void>> logout() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _refreshKey);
      await _storage.delete(key: _userKey);
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (newPassword.length < 8) {
      return const Result.failure(
        ValidationFailure('New password must be at least 8 characters.'),
      );
    }
    // Demo only. Call the change-password endpoint in a real application.
    return const Result.success(null);
  }

  Future<Result<void>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (password.length < AppConstants.minPasswordLength) {
      return Result.failure(
        ValidationFailure(
          'Password must be at least ${AppConstants.minPasswordLength} '
          'characters.',
        ),
      );
    }
    // Demo only. Call the register endpoint in a real application.
    return const Result.success(null);
  }

  Future<Result<void>> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // Demo only. Call the forgot-password endpoint in a real application.
    return const Result.success(null);
  }

  Future<Result<void>> deleteAccount() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // Demo only. Call the delete-account endpoint in a real application,
    // then clear local data as below.
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _refreshKey);
      await _storage.delete(key: _userKey);
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }
}
