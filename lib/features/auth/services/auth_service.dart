import 'package:core_package/core_package.dart';

import '../models/user_model.dart';

/// Everything the app needs from an authentication backend.
///
/// Two implementations ship with the template:
///  - `DemoAuthService`: no server, accepts any valid-looking login.
///  - `RemoteAuthService`: talks to your REST API (see
///    `docs/API_CONTRACT.md`).
///
/// `authServiceProvider` picks one from the `USE_MOCK_AUTH` build flag.
abstract interface class AuthService {
  /// The saved user if a session exists, otherwise `null`.
  Future<UserModel?> currentUser();

  /// Signs in and stores the session.
  Future<Result<UserModel>> login(String email, String password);

  /// Ends the session locally (and on the server where applicable).
  Future<Result<void>> logout();

  /// Creates an account. Does not sign the user in.
  Future<Result<void>> signUp({
    required String name,
    required String email,
    required String password,
  });

  /// Sends a password-reset email.
  Future<Result<void>> sendPasswordReset({required String email});

  /// Changes the signed-in user's password.
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Permanently deletes the account and clears the local session.
  Future<Result<void>> deleteAccount();
}
