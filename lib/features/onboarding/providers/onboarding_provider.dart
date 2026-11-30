import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be overridden in main() with the instance obtained before runApp:
///   ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)], ...)
/// If your app_providers.dart already exposes one, reuse it instead.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('Override sharedPreferencesProvider in main()'),
);

class OnboardingController extends Notifier<bool> {
  static const _key = 'onboarding_seen';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> complete() async {
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
    state = true;
  }
}

/// true once the user has finished (or skipped) onboarding.
final onboardingSeenProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
