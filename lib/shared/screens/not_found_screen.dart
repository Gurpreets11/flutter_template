import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

/// Shown by the router's `errorBuilder` for unknown or invalid routes.
class NotFoundScreen extends StatelessWidget {
  /// Creates a [NotFoundScreen].
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: AppGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: AppStaggeredColumn(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.explore_off_rounded,
                      size: 80, color: scheme.primary),
                  const SizedBox(height: 24),
                  Text(
                    l10n.notFoundTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.notFoundMessage,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: l10n.goHome,
                    icon: Icons.home_rounded,
                    variant: AppButtonVariant.gradient,
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
