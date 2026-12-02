import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../config/app_env.dart';
import '../constants/api_constants.dart';
import 'token_refresher.dart';

BaseOptions _baseOptions() => BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Accept': 'application/json'},
    );

/// A plain [Dio] with no auth interceptors. Used for the token refresh
/// call so it can't recursively trigger itself.
final Provider<Dio> bareDioProvider = Provider<Dio>(
  (ref) => Dio(_baseOptions()),
);

/// Exchanges the refresh token for a new access token.
final Provider<TokenRefresher> tokenRefresherProvider =
    Provider<TokenRefresher>((ref) {
  return TokenRefresher(
    dio: ref.watch(bareDioProvider),
    tokens: ref.watch(tokenStoreProvider),
  );
});

/// The app's configured [Dio]: base URL from [AppEnv], bearer token from
/// secure storage, automatic token refresh on `401`, retry with backoff
/// on transient failures, and request logging.
///
/// Interceptor order matters: [TokenRefreshInterceptor] must come before
/// [AuthInterceptor] so a `401` is refreshed first instead of being
/// treated as a logout.
///
/// The explicit variable types on the providers below are required: the
/// auth and Dio providers depend on each other, and Dart can't infer types
/// around such a loop.
final Provider<Dio> dioProvider = Provider<Dio>((ref) {
  final tokens = ref.watch(tokenStoreProvider);
  final refresher = ref.watch(tokenRefresherProvider);
  final dio = Dio(_baseOptions());

  dio.interceptors.addAll([
    TokenRefreshInterceptor(
      dio: dio,
      refreshToken: refresher.refresh,
      // Read lazily: authProvider itself depends on this Dio (through the
      // auth service), so it must not be read while building it.
      onSessionExpired: () => ref.read(authProvider.notifier).expireSession(),
      skipPaths: ApiConstants.noRefreshPaths,
    ),
    AuthInterceptor(
      getToken: tokens.readAccessToken,
      // Refreshing/expiry is handled by TokenRefreshInterceptor above.
      onUnauthorized: () async {},
    ),
    RetryInterceptor(dio: dio),
    LoggingInterceptor(),
  ]);

  return dio;
});

/// The typed API client. Use it from your repositories:
/// `ref.watch(apiClientProvider).get<T>('/path', fromJson: ...)`.
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
