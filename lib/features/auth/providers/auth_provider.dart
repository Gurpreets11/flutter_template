import 'package:core_package/core_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/config/app_env.dart';
import '../../../core/network/api_client_provider.dart';
import '../services/auth_service.dart';
import '../services/demo_auth_service.dart';
import '../services/remote_auth_service.dart';
import '../services/token_store.dart';
import 'auth_controller.dart';
import 'auth_state.dart';

// Explicit variable types are required on these providers: they depend on
// the Dio providers, which depend back on authProvider, and Dart can't
// infer types around such a loop.
final Provider<SecureStorageService> secureStorageServiceProvider =
    Provider<SecureStorageService>((ref) {
  return SecureStorageServiceImpl();
});

/// Where the session (tokens and cached user) is stored.
final Provider<TokenStore> tokenStoreProvider = Provider<TokenStore>((ref) {
  return TokenStore(ref.watch(secureStorageServiceProvider));
});

/// The auth backend: the demo service while `USE_MOCK_AUTH=true`
/// (default for dev), otherwise the REST service.
final Provider<AuthService> authServiceProvider = Provider<AuthService>((ref) {
  if (AppEnv.useMockAuth) {
    return DemoAuthService(storage: ref.watch(secureStorageServiceProvider));
  }
  return RemoteAuthService(
    api: ref.watch(apiClientProvider),
    tokens: ref.watch(tokenStoreProvider),
  );
});

final StateNotifierProvider<AuthController, AuthState> authProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    authService: ref.watch(authServiceProvider),
    analytics: ref.watch(analyticsServiceProvider),
  );
});
