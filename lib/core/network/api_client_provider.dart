import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../config/app_env.dart';
import '../constants/api_constants.dart';

/// The app's configured [Dio]: base URL from [AppEnv], bearer token from
/// secure storage, automatic token refresh on `401`, retry with backoff
/// on transient failures, and request logging.
///
/// Interceptor order matters: [TokenRefreshInterceptor] must come before
/// [AuthInterceptor] so a `401` is refreshed first instead of being
/// treated as a logout.
final dioProvider = Provider<Dio>((ref) {
  final auth = ref.watch(authServiceProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ),
  );

  dio.interceptors.addAll([
    TokenRefreshInterceptor(
      dio: dio,
      refreshToken: auth.refreshToken,
      onSessionExpired: () => ref.read(authProvider.notifier).expireSession(),
      skipPaths: [ApiConstants.loginPath],
    ),
    AuthInterceptor(
      getToken: auth.readToken,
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
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
