import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/app/app_providers.dart';
import 'package:flutter_template/features/auth/providers/auth_provider.dart';
import 'package:flutter_template/features/onboarding/providers/onboarding_provider.dart';
import 'package:flutter_template/l10n/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Provider overrides that keep tests off platform channels.
Future<List<Override>> baseOverrides({
  InMemorySecureStorage? storage,
  bool onboardingSeen = true,
}) async {
  SharedPreferences.setMockInitialValues({
    if (onboardingSeen) 'onboarding_seen': true,
  });
  final prefs = await SharedPreferences.getInstance();
  return [
    secureStorageServiceProvider.overrideWithValue(
      storage ?? InMemorySecureStorage(),
    ),
    connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
    sharedPreferencesProvider.overrideWithValue(prefs),
  ];
}

/// Makes the test surface tall enough that scrollable screens are fully
/// visible. Reset automatically when the test ends.
void useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// Wraps [home] in the app's theme scope, localizations and providers.
Widget testApp({required Widget home, required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: AppThemeScope(
      config: starterThemeConfig,
      child: MaterialApp(
        theme: starterThemeConfig.toThemeData(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

/// Like [testApp] but driven by a [GoRouter].
Widget testRouterApp({
  required GoRouter router,
  required List<Override> overrides,
}) {
  return ProviderScope(
    overrides: overrides,
    child: AppThemeScope(
      config: starterThemeConfig,
      child: MaterialApp.router(
        theme: starterThemeConfig.toThemeData(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}
