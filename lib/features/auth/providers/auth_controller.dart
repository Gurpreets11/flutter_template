import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_service.dart';
import '../services/auth_service.dart';
import 'auth_state.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required AuthService authService,
    required AnalyticsService analytics,
  })  : _authService = authService,
        _analytics = analytics,
        super(const AuthState()) {
    _checkSession();
  }

  final AuthService _authService;
  final AnalyticsService _analytics;

  Future<void> _checkSession() async {
    try {
      final user = await _authService.currentUser();
      state = state.copyWith(
        status: user != null
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
        user: user,
      );
      if (user != null) _analytics.setUserId(user.id);
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.login(email, password);
    result.when(
      onSuccess: (user) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        );
        _analytics.setUserId(user.id);
        _analytics.logEvent(AnalyticsEvents.login);
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.logout();
    result.when(
      onSuccess: (_) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        _analytics.logEvent(AnalyticsEvents.logout);
        _analytics.setUserId(null);
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  /// Signs the user out because the session can no longer be refreshed.
  /// The login screen shows a "session expired" notice once.
  Future<void> expireSession() async {
    if (state.status != AuthStatus.authenticated) return;
    await _authService.logout();
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      sessionExpired: true,
    );
    _analytics.logEvent(AnalyticsEvents.sessionExpired);
    _analytics.setUserId(null);
  }

  /// Clears the "session expired" flag once the notice has been shown.
  void clearSessionExpired() {
    if (state.sessionExpired) state = state.copyWith(sessionExpired: false);
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.signUp(
      name: name,
      email: email,
      password: password,
    );
    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        _analytics.logEvent(AnalyticsEvents.signUp);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> sendPasswordReset({required String email}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.sendPasswordReset(email: email);
    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  /// Deletes the account and signs the user out. The router redirect
  /// then moves the app to the login screen.
  Future<bool> deleteAccount() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.deleteAccount();
    return result.when(
      onSuccess: (_) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        _analytics.logEvent(AnalyticsEvents.deleteAccount);
        _analytics.setUserId(null);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }
}
