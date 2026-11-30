import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/rating/rate_app_service.dart';
import '../../../core/utils/url_opener.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/logout_tile.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/utils/auth_error_listener.dart';
import '../providers/font_scale_controller.dart';
import '../providers/locale_controller.dart';
import '../providers/notification_settings_controller.dart';
import '../providers/theme_mode_controller.dart';

/// Value used by the language picker for "follow the device language".
const _systemLanguage = 'system';

/// The Settings screen - the single home for account actions and app
/// preferences: profile, change password, delete account, appearance
/// (theme, font size, language), notifications, support, legal links
/// and logout.
///
/// A bottom-nav tab (see `AppShell`).
class SettingsScreen extends ConsumerWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = AppThemeScope.of(context);
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeControllerProvider);
    final fontScale = ref.watch(fontScaleControllerProvider);
    final locale = ref.watch(localeControllerProvider);
    final notificationsEnabled = ref.watch(
      notificationSettingsControllerProvider,
    );
    listenForAuthErrors(context, ref);

    return Scaffold(
      appBar: AppCommonBar(title: l10n.settingsTitle),
      body: ListView(
        // Bottom padding keeps the last item clear of the floating nav bar.
        padding: EdgeInsets.fromLTRB(
          config.spacing.md,
          config.spacing.md,
          config.spacing.md,
          110,
        ),
        children: [
          if (user != null)
            AppCard(
              onTap: () => context.go('/profile'),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: config.primary,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(color: config.onPrimary),
                    ),
                  ),
                  SizedBox(width: config.spacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          user.email,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          SizedBox(height: config.spacing.md),
          _SectionLabel(l10n.sectionAccount),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_reset_outlined),
                  title: Text(l10n.changePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/change-password'),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline, color: config.error),
                  title: Text(
                    l10n.deleteAccount,
                    style: TextStyle(color: config.error),
                  ),
                  onTap: () => _deleteAccount(context, ref, l10n),
                ),
              ],
            ),
          ),
          SizedBox(height: config.spacing.md),
          _SectionLabel(l10n.sectionAppearance),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.themeLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(height: config.spacing.sm),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                      icon: const Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                      icon: const Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                      icon: const Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    ref
                        .read(themeModeControllerProvider.notifier)
                        .setThemeMode(selection.first);
                  },
                ),
                SizedBox(height: config.spacing.md),
                Text(
                  l10n.fontSizeLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(height: config.spacing.sm),
                SegmentedButton<AppFontScale>(
                  segments: [
                    for (final option in AppFontScale.values)
                      ButtonSegment(
                        value: option,
                        label: Text(_fontLabel(l10n, option)),
                      ),
                  ],
                  selected: {fontScale},
                  onSelectionChanged: (selection) {
                    ref
                        .read(fontScaleControllerProvider.notifier)
                        .setScale(selection.first);
                  },
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language),
                  title: Text(l10n.languageLabel),
                  subtitle: Text(
                    locale == null
                        ? l10n.languageSystem
                        : languageDisplayName(locale),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickLanguage(context, ref, l10n),
                ),
              ],
            ),
          ),
          SizedBox(height: config.spacing.md),
          _SectionLabel(l10n.sectionNotifications),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.pushNotifications),
              value: notificationsEnabled,
              onChanged: (value) {
                ref
                    .read(notificationSettingsControllerProvider.notifier)
                    .setEnabled(value);
              },
            ),
          ),
          SizedBox(height: config.spacing.md),
          _SectionLabel(l10n.sectionSupport),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l10n.contactUs),
                  subtitle: const Text(AppConstants.supportEmail),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _contactUs(context, l10n),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.privacyPolicy),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _openLink(
                    context,
                    l10n,
                    AppConstants.privacyPolicyUrl,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.termsOfService),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _openLink(
                    context,
                    l10n,
                    AppConstants.termsOfServiceUrl,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.star_outline_rounded),
                  title: Text(l10n.rateApp),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _rateApp(context, ref, l10n),
                ),
                const Divider(height: 1),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    final version = snapshot.data?.version;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.info_outline),
                      title: Text(l10n.aboutUs),
                      subtitle: Text(
                        version != null
                            ? l10n.appNameVersion(AppConstants.appName, version)
                            : AppConstants.appName,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppDialogs.showAlert(
                        context,
                        title: l10n.aboutTitle(AppConstants.appName),
                        message: version != null
                            ? l10n.versionLabel(version)
                            : l10n.versionUnavailable,
                        dismissLabel: l10n.ok,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: config.spacing.md),
          LogoutTile(onLogout: () => ref.read(authProvider.notifier).logout()),
        ],
      ),
    );
  }

  String _fontLabel(AppLocalizations l10n, AppFontScale scale) {
    return switch (scale) {
      AppFontScale.small => l10n.fontSmall,
      AppFontScale.medium => l10n.fontMedium,
      AppFontScale.large => l10n.fontLarge,
    };
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final choice = await AppDialogs.showActionSheet<String>(
      context,
      title: l10n.languageLabel,
      items: [
        AppActionSheetItem(
          label: l10n.languageSystem,
          value: _systemLanguage,
          icon: Icons.phone_android_outlined,
        ),
        for (final locale in AppLocalizations.supportedLocales)
          AppActionSheetItem(
            label: languageDisplayName(locale),
            value: locale.languageCode,
            icon: Icons.language,
          ),
      ],
    );
    if (choice == null) return;
    await ref
        .read(localeControllerProvider.notifier)
        .setLocale(choice == _systemLanguage ? null : Locale(choice));
  }

  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await AppDialogs.showConfirm(
      context,
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountMessage,
      confirmLabel: l10n.deleteAccountConfirm,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed) return;
    // On success the router redirect moves the app to the login screen;
    // on failure listenForAuthErrors shows the error.
    await ref.read(authProvider.notifier).deleteAccount();
  }

  Future<void> _contactUs(BuildContext context, AppLocalizations l10n) async {
    final launched = await openExternalUrl(
      Uri(scheme: 'mailto', path: AppConstants.supportEmail),
    );
    if (!launched && context.mounted) {
      await AppDialogs.showAlert(
        context,
        title: l10n.contactUs,
        message: l10n.contactMessage(AppConstants.supportEmail),
        dismissLabel: l10n.ok,
      );
    }
  }

  Future<void> _rateApp(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    try {
      await ref.read(rateAppServiceProvider).openStoreListing();
    } catch (_) {
      if (context.mounted) {
        AppSnackbar.showError(context, l10n.couldNotOpenLink);
      }
    }
  }

  Future<void> _openLink(
    BuildContext context,
    AppLocalizations l10n,
    String url,
  ) async {
    final launched = await openExternalUrl(Uri.parse(url));
    if (!launched && context.mounted) {
      AppSnackbar.showError(context, l10n.couldNotOpenLink);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: primaryColor),
      ),
    );
  }
}
