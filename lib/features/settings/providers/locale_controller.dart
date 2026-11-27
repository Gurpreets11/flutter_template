import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import 'theme_mode_controller.dart' show appPreferencesServiceProvider;

/// Language names shown in the picker, written in their own language.
/// Add an entry here when you add a new `app_<code>.arb` file.
const _languageNames = {
  'en': 'English',
  'es': 'Español',
};

/// The display name for [locale] in its own language.
String languageDisplayName(Locale locale) =>
    _languageNames[locale.languageCode] ?? locale.languageCode.toUpperCase();

/// Manages the user's chosen app language, persisting it via
/// [AppPreferencesService]. A `null` state means "follow the device
/// language".
class LocaleController extends StateNotifier<Locale?> {
  /// Creates a [LocaleController], loading any persisted choice.
  LocaleController({required AppPreferencesService preferences})
      : _preferences = preferences,
        super(null) {
    _loadPersisted();
  }

  final AppPreferencesService _preferences;

  static const _key = 'app_locale';

  Future<void> _loadPersisted() async {
    final code = await _preferences.getString(key: _key);
    if (code == null) return;
    final isSupported = AppLocalizations.supportedLocales
        .any((locale) => locale.languageCode == code);
    if (isSupported) state = Locale(code);
  }

  /// Sets the app language, or follows the device language when
  /// [locale] is `null`.
  Future<void> setLocale(Locale? locale) async {
    state = locale;
    if (locale == null) {
      await _preferences.remove(key: _key);
    } else {
      await _preferences.setString(key: _key, value: locale.languageCode);
    }
  }
}

/// The current app [Locale] override (`null` = device language).
final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale?>((ref) {
  return LocaleController(
    preferences: ref.watch(appPreferencesServiceProvider),
  );
});
