import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/app_localizations.dart';

import '../../../theme/app_palette.dart';

/// Starter dashboard. Replace the placeholder tiles and list with your
/// app's content; the structure (gradient backdrop, staggered entry, soft
/// cards) is what's meant to be reused.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Placeholder quick actions - replace with real ones.
    const actions = [
      (Icons.explore_rounded, 'Explore'),
      (Icons.chat_bubble_rounded, 'Messages'),
      (Icons.favorite_rounded, 'Favorites'),
      (Icons.insights_rounded, 'Insights'),
    ];

    return Scaffold(
      extendBody: true,
      body: AppGradientBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            // Bottom padding keeps content clear of the floating nav bar.
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            child: AppStaggeredColumn(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.homeGreeting,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.homeSubtitle,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppPalette.primaryGradient,
                      ),
                      child:
                          Icon(Icons.person_rounded, color: scheme.onPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AppSoftCard(
                  gradient: AppPalette.heroGradient,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Starter dashboard',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Replace this card with your app\'s key metric or call to action.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.25,
                  children: [
                    for (final a in actions)
                      AppSoftCard(
                        onTap: () {},
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: scheme.primary.withValues(alpha: 0.12),
                              ),
                              child: Icon(a.$1, color: scheme.primary),
                            ),
                            const SizedBox(height: 10),
                            Text(a.$2, style: theme.textTheme.labelLarge),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
