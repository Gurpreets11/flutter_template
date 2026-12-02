import 'package:flutter/foundation.dart';

import 'user_model.dart';

/// What the backend returns from login and register-and-sign-in: the
/// access token, an optional refresh token, and the user.
@immutable
class AuthSession {
  /// Creates an [AuthSession].
  const AuthSession({
    required this.accessToken,
    required this.user,
    this.refreshToken,
  });

  /// Parses the login response (see `docs/API_CONTRACT.md`).
  factory AuthSession.fromJson(dynamic json) {
    final map = json as Map<String, dynamic>;
    return AuthSession(
      accessToken: map['access_token'] as String,
      refreshToken: map['refresh_token'] as String?,
      user: UserModel.fromJson(map['user'] as Map<String, dynamic>),
    );
  }

  /// Short-lived bearer token sent with every request.
  final String accessToken;

  /// Long-lived token used to get a new access token. `null` when the
  /// backend doesn't issue one.
  final String? refreshToken;

  /// The signed-in user.
  final UserModel user;
}
