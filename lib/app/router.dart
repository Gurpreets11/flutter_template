import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/analytics/analytics_service.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/providers/auth_state.dart';
import '../features/auth/screens/change_password_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/sign_up_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/onboarding/providers/onboarding_provider.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../shared/app_shell.dart';
import '../shared/screens/not_found_screen.dart';

/// Notifies [GoRouter] to re-run its `redirect` callback whenever auth
/// state changes (login/logout/session check completing) — without
/// this, the router would only re-evaluate on navigation events, so a
/// login succeeding wouldn't automatically move you off `/login`.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}

/// Screens a signed-out user may open.
const _publicPaths = {'/login', '/sign-up', '/forgot-password', '/onboarding'};

/// The app's routing rules as a pure function, so they can be unit
/// tested without building a router. Returns the location to redirect
/// to, or `null` to stay on [location].
///
/// Every state resolves to one stable destination that itself returns
/// `null`, so the rules can never loop.
String? resolveRedirect({
  required AuthStatus status,
  required String location,
  required bool seenOnboarding,
}) {
  switch (status) {
    // Still checking for a saved session: stay on splash.
    case AuthStatus.unknown:
      return location == '/splash' ? null : '/splash';

    // Signed in: keep them off splash and all auth/onboarding screens.
    case AuthStatus.authenticated:
      return (location == '/splash' || _publicPaths.contains(location))
          ? '/home'
          : null;

    // Signed out.
    case AuthStatus.unauthenticated:
      // First launch: onboarding only.
      if (!seenOnboarding) {
        return location == '/onboarding' ? null : '/onboarding';
      }
      // Onboarding done: never show splash/onboarding again, only public
      // screens.
      if (location == '/splash' || location == '/onboarding') return '/login';
      return _publicPaths.contains(location) ? null : '/login';
  }
}

/// The app's router. Depends on [authProvider] for its
/// redirect logic — see [resolveRedirect] for the routing rules.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    errorBuilder: (context, state) => const NotFoundScreen(),
    redirect: (context, state) => resolveRedirect(
      status: ref.read(authProvider).status,
      location: state.matchedLocation,
      seenOnboarding: ref.read(onboardingSeenProvider),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen()),
      GoRoute(
          path: '/sign-up', builder: (context, state) => const SignUpScreen()),
      GoRoute(
          path: '/forgot-password',
          builder: (context, state) => const ForgotPasswordScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );

  // Log a screen view whenever the location changes (covers shell tabs too).
  final analytics = ref.read(analyticsServiceProvider);
  var lastScreen = '';
  void logScreenView() {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path.isEmpty || path == lastScreen) return;
    lastScreen = path;
    analytics.logScreenView(path);
  }

  router.routerDelegate.addListener(logScreenView);
  ref.onDispose(() => router.routerDelegate.removeListener(logScreenView));

  return router;
});
