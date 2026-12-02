/// Network settings and endpoint paths. The base URL is not here: it
/// comes from the build environment (`AppEnv.apiBaseUrl`, set per flavor
/// in `env/*.json`).
///
/// The paths below follow `docs/API_CONTRACT.md`; change them to match
/// your backend.
abstract final class ApiConstants {
  /// How long to wait while opening a connection.
  static const connectTimeout = Duration(seconds: 15);

  /// How long to wait for a response.
  static const receiveTimeout = Duration(seconds: 15);

  static const loginPath = '/auth/login';
  static const registerPath = '/auth/register';
  static const refreshPath = '/auth/refresh';
  static const logoutPath = '/auth/logout';
  static const forgotPasswordPath = '/auth/forgot-password';
  static const changePasswordPath = '/auth/change-password';
  static const deleteAccountPath = '/auth/account';

  /// Requests to these paths never trigger a token refresh on `401`
  /// (a failed login must not be "refreshed", and a refresh must not
  /// refresh itself).
  static const noRefreshPaths = [
    loginPath,
    registerPath,
    refreshPath,
    logoutPath,
    forgotPasswordPath,
  ];
}
