import 'package:core_package/core_package.dart';
import 'package:flutter_template/core/analytics/analytics_service.dart';

/// In-memory replacement for the platform secure storage.
class InMemorySecureStorage implements SecureStorageService {
  final Map<String, String> data = {};

  @override
  Future<void> write({required String key, required String value}) async {
    data[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => data[key];

  @override
  Future<void> delete({required String key}) async {
    data.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    data.clear();
  }
}

/// A connectivity service that never touches platform channels.
class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({this.connected = true});

  final bool connected;

  @override
  Future<bool> get isConnected async => connected;

  @override
  Stream<bool> get onConnectivityChanged => const Stream<bool>.empty();
}

/// Records analytics calls so tests can assert on them.
class RecordingAnalytics implements AnalyticsService {
  final List<String> events = [];
  final List<String> screens = [];
  final List<String?> userIds = [];

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? parameters}) async {
    events.add(name);
  }

  @override
  Future<void> logScreenView(String screenName) async {
    screens.add(screenName);
  }

  @override
  Future<void> setUserId(String? userId) async {
    userIds.add(userId);
  }
}
