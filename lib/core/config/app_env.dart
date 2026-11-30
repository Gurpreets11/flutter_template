/// Build-time configuration injected with --dart-define / --dart-define-from-file.
///
///   flutter run --dart-define-from-file=env/dev.json
///   flutter build apk --dart-define-from-file=env/prod.json
enum AppFlavor { dev, staging, prod }

class AppEnv {
  const AppEnv._();

  static const String _flavorName =
      String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'https://api.dev.example.com');

  /// Use the in-memory demo auth instead of the real backend.
  static const bool useMockAuth =
      bool.fromEnvironment('USE_MOCK_AUTH', defaultValue: true);

  /// Forward errors to the crash reporter (see lib/app/bootstrap.dart).
  static const bool enableCrashReporting =
      bool.fromEnvironment('ENABLE_CRASH_REPORTING', defaultValue: false);

  static AppFlavor get flavor => AppFlavor.values
      .firstWhere((f) => f.name == _flavorName, orElse: () => AppFlavor.dev);

  static bool get isProd => flavor == AppFlavor.prod;
}
