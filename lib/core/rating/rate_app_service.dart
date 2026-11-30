import 'package:core_package/core_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../features/settings/providers/theme_mode_controller.dart'
    show appPreferencesServiceProvider;
import '../constants/app_constants.dart';

/// Asks for a store review at a good moment, and powers the "Rate this
/// app" settings row.
class RateAppService {
  /// Creates a [RateAppService].
  RateAppService({
    required AppPreferencesService preferences,
    InAppReview? inAppReview,
  })  : _preferences = preferences,
        _inAppReview = inAppReview ?? InAppReview.instance;

  final AppPreferencesService _preferences;
  final InAppReview _inAppReview;

  static const _sessionsKey = 'rate_app_sessions';
  static const _lastPromptKey = 'rate_app_last_prompt_at';

  /// Counts this session and, once the user has had
  /// [AppConstants.rateAppMinSessions] sessions and hasn't been asked
  /// within [AppConstants.rateAppCooldown], shows the system review
  /// prompt. Safe to call on every session; it never throws.
  Future<void> maybePrompt() async {
    try {
      final stored = await _preferences.getDouble(key: _sessionsKey);
      final sessions = (stored ?? 0).toInt() + 1;
      await _preferences.setDouble(
          key: _sessionsKey, value: sessions.toDouble());
      if (sessions < AppConstants.rateAppMinSessions) return;

      final lastRaw = await _preferences.getString(key: _lastPromptKey);
      final last = lastRaw == null ? null : DateTime.tryParse(lastRaw);
      if (last != null &&
          DateTime.now().difference(last) < AppConstants.rateAppCooldown) {
        return;
      }

      if (!await _inAppReview.isAvailable()) return;
      await _preferences.setString(
        key: _lastPromptKey,
        value: DateTime.now().toIso8601String(),
      );
      await _inAppReview.requestReview();
    } catch (error) {
      AppLogger.warning('Rate prompt skipped: $error', tag: 'rating');
    }
  }

  /// Opens the app's store page. Throws if no store is available.
  Future<void> openStoreListing() {
    final id = AppConstants.iosAppStoreId;
    return _inAppReview.openStoreListing(appStoreId: id.isEmpty ? null : id);
  }
}

/// The rate-the-app service.
final rateAppServiceProvider = Provider<RateAppService>((ref) {
  return RateAppService(preferences: ref.watch(appPreferencesServiceProvider));
});
