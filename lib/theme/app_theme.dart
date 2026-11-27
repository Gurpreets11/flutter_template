import 'package:core_package/core_package.dart';

import 'app_palette.dart';

/// This app's brand theme configuration.
///
/// **This is the one file a new app built from this template needs to
/// change to look different** - and it only wires [AppPalette] into
/// [AppThemeConfig]. Change the colors in `app_palette.dart`; nothing in
/// `features/` or `shared/` hardcodes a color.
const AppThemeConfig starterThemeConfig = AppThemeConfig(
  primary: AppPalette.primary,
  secondary: AppPalette.secondary,
  background: AppPalette.background,
  surface: AppPalette.surface,
  error: AppPalette.error,
);
