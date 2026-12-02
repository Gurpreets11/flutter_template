import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';

import '../../features/auth/services/token_store.dart';
import '../constants/api_constants.dart';

/// Exchanges the stored refresh token for a new access token.
///
/// Uses a [Dio] **without** the auth interceptors, so a failing refresh
/// can never trigger itself.
class TokenRefresher {
  /// Creates a [TokenRefresher].
  TokenRefresher({required Dio dio, required TokenStore tokens})
      : _dio = dio,
        _tokens = tokens;

  final Dio _dio;
  final TokenStore _tokens;

  /// Returns the new access token, or `null` when refreshing isn't
  /// possible (no refresh token, rejected, offline, bad response). A
  /// `null` result signs the user out.
  Future<String?> refresh() async {
    try {
      final refreshToken = await _tokens.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;

      final response = await _dio.post<dynamic>(
        ApiConstants.refreshPath,
        data: {'refresh_token': refreshToken},
      );

      final data = response.data;
      if (data is! Map) return null;
      final access = data['access_token'];
      if (access is! String || access.isEmpty) return null;
      final rotated = data['refresh_token'];

      await _tokens.saveTokens(
        accessToken: access,
        refreshToken: rotated is String && rotated.isNotEmpty ? rotated : null,
      );
      return access;
    } catch (error) {
      AppLogger.warning('Token refresh failed: $error', tag: 'auth');
      return null;
    }
  }
}
