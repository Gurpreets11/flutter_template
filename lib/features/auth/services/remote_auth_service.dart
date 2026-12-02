import 'package:core_package/core_package.dart';

import '../../../core/constants/api_constants.dart';
import '../models/auth_session.dart';
import '../models/user_model.dart';
import 'auth_service.dart';
import 'token_store.dart';

/// REST implementation of [AuthService]. The endpoints, request bodies
/// and responses are described in `docs/API_CONTRACT.md`; change the
/// paths in `ApiConstants` or the parsing in `AuthSession.fromJson` if
/// your backend differs.
///
/// Error messages come from the server's response body (`message`),
/// via core_package's `ExceptionMapper`.
class RemoteAuthService implements AuthService {
  /// Creates a [RemoteAuthService].
  RemoteAuthService({required ApiClient api, required TokenStore tokens})
      : _api = api,
        _tokens = tokens;

  final ApiClient _api;
  final TokenStore _tokens;

  @override
  Future<UserModel?> currentUser() async {
    final token = await _tokens.readAccessToken();
    if (token == null || token.isEmpty) return null;
    return _tokens.readUser();
  }

  @override
  Future<Result<UserModel>> login(String email, String password) async {
    final result = await _api.post<AuthSession>(
      ApiConstants.loginPath,
      data: {'email': email, 'password': password},
      fromJson: AuthSession.fromJson,
    );
    return result.when<Future<Result<UserModel>>>(
      onSuccess: (session) async {
        try {
          await _tokens.saveSession(session);
          return Result<UserModel>.success(session.user);
        } catch (error) {
          return Result<UserModel>.failure(ExceptionMapper.toFailure(error));
        }
      },
      onFailure: (failure) async => Result<UserModel>.failure(failure),
    );
  }

  @override
  Future<Result<void>> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _api.post<void>(
      ApiConstants.registerPath,
      data: {'name': name, 'email': email, 'password': password},
      fromJson: (_) {},
    );
  }

  @override
  Future<Result<void>> sendPasswordReset({required String email}) {
    return _api.post<void>(
      ApiConstants.forgotPasswordPath,
      data: {'email': email},
      fromJson: (_) {},
    );
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _api.post<void>(
      ApiConstants.changePasswordPath,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      fromJson: (_) {},
    );
  }

  @override
  Future<Result<void>> logout() async {
    // Best effort: tell the server, but always sign out locally even if
    // the request fails (offline, expired token, server error).
    await _api.post<void>(ApiConstants.logoutPath, fromJson: (_) {});
    return _clearSession();
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final result = await _api.delete<void>(
      ApiConstants.deleteAccountPath,
      fromJson: (_) {},
    );
    return result.when<Future<Result<void>>>(
      onSuccess: (_) => _clearSession(),
      onFailure: (failure) async => Result<void>.failure(failure),
    );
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
