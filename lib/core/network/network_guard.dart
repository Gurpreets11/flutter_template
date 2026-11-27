import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/l10n/app_localizations.dart';

import 'connectivity_provider.dart';

/// Call before an action that needs the network. Shows a snackbar and
/// returns false when offline.
///
///   if (!ensureOnline(context, ref)) return;
///   await ref.read(authProvider.notifier).login(...);
bool ensureOnline(BuildContext context, WidgetRef ref) {
  final online = ref.read(isOnlineProvider).value ?? true;
  if (!online) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.noInternet)));
  }
  return online;
}
