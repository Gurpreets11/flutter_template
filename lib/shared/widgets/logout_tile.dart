import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/app_localizations.dart';

/// Shows a confirmation dialog, then runs [onLogout] if the user confirms.
Future<void> confirmAndLogout(
  BuildContext context,
  Future<void> Function() onLogout,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await AppDialogs.showConfirm(
    context,
    title: l10n.logoutTitle,
    message: l10n.logoutMessage,
    confirmLabel: l10n.logoutConfirm,
    cancelLabel: l10n.cancel,
    isDestructive: true,
  );
  if (confirmed) await onLogout();
}

/// Ready-made "Log out" row for Profile / Settings screens.
///
///   LogoutTile(onLogout: () => ref.read(authProvider.notifier).logout())
class LogoutTile extends StatelessWidget {
  const LogoutTile({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AppSoftCard(
      padding: EdgeInsets.zero,
      onTap: () => confirmAndLogout(context, onLogout),
      child: ListTile(
        leading: Icon(Icons.logout_rounded, color: scheme.error),
        title: Text(
          l10n.logoutConfirm,
          style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
