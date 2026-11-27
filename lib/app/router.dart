import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// The app's router. Depends on [authProvider] for its
/// redirect logic — see each `case` below for the routing rules.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    errorBuilder: (context, state) => const NotFoundScreen(),
    redirect: (context, state) {
      final status = ref.read(authProvider).status;
      final loc = state.matchedLocation;
      final seenOnboarding = ref.read(onboardingSeenProvider);
      const publicPaths = {'/login', '/sign-up', '/forgot-password', '/onboarding'};

      switch (status) {
      // Still checking for a saved session: stay on splash.
        case AuthStatus.unknown:
          return loc == '/splash' ? null : '/splash';

      // Signed in: keep them off splash and all auth/onboarding screens.
        case AuthStatus.authenticated:
          return (loc == '/splash' || publicPaths.contains(loc)) ? '/home' : null;

      // Signed out.
        case AuthStatus.unauthenticated:
        // First launch: onboarding only.
          if (!seenOnboarding) return loc == '/onboarding' ? null : '/onboarding';
          // Onboarding done: never show splash/onboarding again, only public screens.
          if (loc == '/splash' || loc == '/onboarding') return '/login';
          return publicPaths.contains(loc) ? null : '/login';
      }
    },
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
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/sign-up', builder: (context, state) => const SignUpScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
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
});
