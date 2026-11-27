import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'widgets/shell_back_handler.dart';

/// Wraps every authenticated screen with the floating bottom navigation
/// bar (Home / Profile / Settings) and the Android back-button behavior
/// (back goes to Home first; on Home, press back twice to exit).
///
/// The offline banner is provided once at the app root by
/// [AppConnectivityBanner] (see `app/app.dart`), so it is not repeated
/// here.
///
/// ```dart
/// ShellRoute(
///   builder: (context, state, child) => AppShell(child: child),
///   routes: [...],
/// )
/// ```
class AppShell extends StatelessWidget {
  /// Creates an [AppShell].
  const AppShell({required this.child, super.key});

  /// The routed screen content.
  final Widget child;

  static const _tabRoutes = ['/home', '/profile', '/settings'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).matchedLocation;
    final currentTabIndex =
        _tabRoutes.indexOf(location).clamp(0, _tabRoutes.length - 1);

    return ShellBackHandler(
      isHome: location == _tabRoutes.first,
      onGoHome: () => context.go(_tabRoutes.first),
      message: l10n.pressBackAgainToExit,
      child: Scaffold(
        extendBody: true,
        body: child,
        bottomNavigationBar: AppFloatingNavBar(
          currentIndex: currentTabIndex,
          onTap: (index) => context.go(_tabRoutes[index]),
          items: [
            AppNavItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: l10n.navHome,
            ),
            AppNavItem(
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              label: l10n.navProfile,
            ),
            AppNavItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings_rounded,
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
