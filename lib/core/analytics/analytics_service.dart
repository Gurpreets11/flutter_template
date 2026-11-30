import 'package:core_package/core_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A thin analytics contract. Implement it for Firebase Analytics,
/// Mixpanel, etc., and return that implementation from
/// [analyticsServiceProvider]; the rest of the app doesn't change.
abstract interface class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, Object?>? parameters});

  Future<void> logScreenView(String screenName);

  /// Associates events with a signed-in user. Pass `null` on logout.
  Future<void> setUserId(String? userId);
}

/// Default implementation: writes events to the debug log only.
class ConsoleAnalyticsService implements AnalyticsService {
  @override
  Future<void> logEvent(String name, {Map<String, Object?>? parameters}) async {
    AppLogger.info('event: $name ${parameters ?? const {}}', tag: 'analytics');
  }

  @override
  Future<void> logScreenView(String screenName) async {
    AppLogger.info('screen: $screenName', tag: 'analytics');
  }

  @override
  Future<void> setUserId(String? userId) async {
    AppLogger.info('user: ${userId ?? '(none)'}', tag: 'analytics');
  }
}

/* Example: Firebase Analytics (after `flutterfire configure`)

class FirebaseAnalyticsService implements AnalyticsService {
  final _analytics = FirebaseAnalytics.instance;

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? parameters}) =>
      _analytics.logEvent(name: name, parameters: parameters?.cast());

  @override
  Future<void> logScreenView(String screenName) =>
      _analytics.logScreenView(screenName: screenName);

  @override
  Future<void> setUserId(String? userId) => _analytics.setUserId(id: userId);
}
*/

/// Event names used by the template, kept in one place.
abstract final class AnalyticsEvents {
  static const login = 'login';
  static const signUp = 'sign_up';
  static const logout = 'logout';
  static const deleteAccount = 'delete_account';
  static const sessionExpired = 'session_expired';
}

/// The analytics backend used by the app.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return ConsoleAnalyticsService();
});
