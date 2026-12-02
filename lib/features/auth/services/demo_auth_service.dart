import 'package:core_package/core_package.dart';

import '../../../core/constants/app_constants.dart';
import '../models/auth_session.dart';
import '../models/user_model.dart';
import 'auth_service.dart';
import 'token_store.dart';

/// Demo backend used while `USE_MOCK_AUTH=true`: no server, any valid
/// looking login succeeds (password of at least 8 characters). The
/// session is kept in secure storage so it survives restarts.
class DemoAuthService implements AuthService {
  /// Creates a [DemoAuthService].
  DemoAuthService({required SecureStorageService storage})
      : _tokens = TokenStore(storage);

  final TokenStore _tokens;

  static const _latency = Duration(milliseconds: 600);

  @override
  Future<UserModel?> currentUser() => _tokens.readUser();

  /// The current access token (demo-only helper, used by tests).
  Future<String?> readToken() => _tokens.readAccessToken();

  /// Issues a fresh fake token while a refresh token is stored (demo-only
  /// helper, used by tests).
  Future<String?> refreshToken() async {
    try {
      final refresh = await _tokens.readRefreshToken();
      if (refresh == null) return null;
      final token = 'demo-token-${DateTime.now().millisecondsSinceEpoch}';
      await _tokens.saveTokens(accessToken: token);
      return token;
    } catch (error) {
      AppLogger.error('Token refresh failed', error: error);
      return null;
    }
  }

  @override
  Future<Result<UserModel>> login(String email, String password) async {
    await Future<void>.delayed(_latency);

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
      await _tokens.saveSession(
        AuthSession(
          accessToken: 'demo-token',
          refreshToken: 'demo-refresh-token',
          user: user,
        ),
      );
      return Result.success(user);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> logout() => _clearSession();

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_latency);
    if (newPassword.length < AppConstants.minPasswordLength) {
      return Result.failure(
        ValidationFailure(
          'New password must be at least '
          '${AppConstants.minPasswordLength} characters.',
        ),
      );
    }
    return const Result.success(null);
  }

  @override
  Future<Result<void>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (password.length < AppConstants.minPasswordLength) {
      return Result.failure(
        ValidationFailure(
          'Password must be at least ${AppConstants.minPasswordLength} '
          'characters.',
        ),
      );
    }
    return const Result.success(null);
  }

  @override
  Future<Result<void>> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    await Future<void>.delayed(_latency);
    return _clearSession();
  }

  Future<Result<void>> _clearSession() async {
    try {
      await _tokens.clear();
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }
}
