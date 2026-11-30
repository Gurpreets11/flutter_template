import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/l10n/app_localizations.dart';
import '../core/constants/app_constants.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/settings/providers/font_scale_controller.dart';
import '../features/settings/providers/locale_controller.dart';
import '../features/settings/providers/theme_mode_controller.dart';
import '../theme/app_theme.dart';
import 'app_providers.dart';
import 'biometric_lock_gate.dart';
import 'router.dart';
import 'update_required_gate.dart';

/// The app's root widget. Wraps [MaterialApp.router] with
/// [AppThemeScope] so every shared widget in `core_package` can read
/// [starterThemeConfig] via `AppThemeScope.of(context)`, and wraps the
/// routed content with (outermost to innermost): [UpdateRequiredGate],
/// [BiometricLockGate], [AppConnectivityBanner], a `MediaQuery`
/// override (font scale), and [AppIdleTimeoutGuard] — each toggled via
/// [featureFlagsProvider] where applicable.
class StarterApp extends ConsumerWidget {
  /// Creates a [StarterApp].
  const StarterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final connectivityService = ref.watch(connectivityServiceProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final fontScale = ref.watch(fontScaleControllerProvider);
    final locale = ref.watch(localeControllerProvider);
    final featureFlags = ref.watch(featureFlagsProvider);
    final biometricLockService = ref.watch(biometricLockServiceProvider);
    final updateCheckService = ref.watch(updateCheckServiceProvider);

    return AppThemeScope(
      config: starterThemeConfig,
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: starterThemeConfig.toThemeData(),
        darkTheme: starterThemeConfig.toThemeData(brightness: Brightness.dark),
        themeMode: themeMode,
        locale: locale,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => UpdateRequiredGate(
          enabled: featureFlags.enableForceUpdateCheck,
          service: updateCheckService,
          child: BiometricLockGate(
            enabled: featureFlags.enableBiometricLock,
            service: biometricLockService,
            child: AppConnectivityBanner(
              connectivityService: connectivityService,
              message: Localizations.of<AppLocalizations>(
                    context,
                    AppLocalizations,
                  )?.noInternet ??
                  'No internet connection',
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(fontScale.scale)),
                child: AppIdleTimeoutGuard(
                  enabled: featureFlags.enableIdleTimeout,
                  timeout: const Duration(minutes: 10),
                  onTimeout: () => ref.read(authProvider.notifier).logout(),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
