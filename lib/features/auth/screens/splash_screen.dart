import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';

/// The initial screen shown while the router's redirect logic
/// determines whether a session exists. This screen itself doesn't
/// navigate anywhere — see `app/router.dart`'s `redirect` callback,
/// which watches `authProvider` and routes to `/login` or
/// `/home` once the status is known.
class SplashScreen extends StatelessWidget {
  /// Creates a [SplashScreen].
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);

    return Scaffold(
      body: AppGradientBackground(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Opacity(
              opacity: v.clamp(0, 1),
              child: Transform.scale(scale: v, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.apps_rounded, size: 72, color: config.primary),
                SizedBox(height: config.spacing.md),
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(config.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
