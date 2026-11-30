import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/rating/rate_app_service.dart';
import '../l10n/app_localizations.dart';

/// Wraps every authenticated screen with the floating bottom navigation
/// bar (Home / Profile / Settings) and the Android back-button behavior:
/// back goes to Home first, and on Home a second press within
/// [_exitWindow] exits the app.
///
/// The offline banner is provided once at the app root by
/// [AppConnectivityBanner] (see `app/app.dart`).
///
/// ```dart
/// ShellRoute(
///   builder: (context, state, child) => AppShell(child: child),
///   routes: [...],
/// )
/// ```
class AppShell extends ConsumerStatefulWidget {
  /// Creates an [AppShell].
  const AppShell({required this.child, super.key});

  /// The routed screen content.
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const _tabRoutes = ['/home', '/profile', '/settings'];

  /// How long after the first back press a second press still exits.
  static const _exitWindow = Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    // Counts this session and asks for a store review when appropriate.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(rateAppServiceProvider).maybePrompt();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).matchedLocation;
    final currentTabIndex =
        _tabRoutes.indexOf(location).clamp(0, _tabRoutes.length - 1);

    return AppExitGuard(
      behavior: AppExitBehavior.doubleTapToExit,
      doubleTapHint: l10n.pressBackAgainToExit,
      doubleTapWindow: _exitWindow,
      // Lifts the hint above the floating nav bar.
      hintMargin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      isAtRoot: location == _tabRoutes.first,
      onBackFromNonRoot: () => context.go(_tabRoutes.first),
      child: Scaffold(
        extendBody: true,
        body: widget.child,
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: currentTabIndex,
          onTap: (index) => context.go(_tabRoutes[index]),
          items: [
            AppBottomNavItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: l10n.navHome,
            ),
            AppBottomNavItem(
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              label: l10n.navProfile,
            ),
            AppBottomNavItem(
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
