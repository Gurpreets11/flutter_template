import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/logout_tile.dart';
import '../../auth/providers/auth_provider.dart';

/// The profile screen - shows the current user's details with actions
/// to change their password or log out. New apps built from this
/// template extend this with real profile fields (avatar upload,
/// organization, role, etc.) as the backend supports them.
class ProfileScreen extends ConsumerWidget {
  /// Creates a [ProfileScreen].
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = AppThemeScope.of(context);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppCommonBar(title: l10n.profileTitle),
      body: user == null
          ? AppEmptyState(
              title: l10n.noProfileTitle,
              message: l10n.noProfileMessage,
            )
          : SingleChildScrollView(
              // Bottom padding keeps content clear of the floating nav bar.
              padding: EdgeInsets.fromLTRB(
                config.spacing.md,
                config.spacing.md,
                config.spacing.md,
                110,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: config.primary,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: config.onPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: config.spacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: config.spacing.xs / 2),
                              Text(
                                user.email,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: config.spacing.md),
                  AppButton(
                    label: l10n.changePassword,
                    variant: AppButtonVariant.outlined,
                    icon: Icons.lock_reset_outlined,
                    onPressed: () => context.push('/change-password'),
                  ),
                  SizedBox(height: config.spacing.md),
                  LogoutTile(
                    onLogout: () => ref.read(authProvider.notifier).logout(),
                  ),
                ],
              ),
            ),
    );
  }
}
