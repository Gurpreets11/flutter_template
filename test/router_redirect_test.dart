import 'package:flutter_template/app/router.dart';
import 'package:flutter_template/features/auth/providers/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? redirect(
    AuthStatus status,
    String location, {
    bool seenOnboarding = true,
  }) =>
      resolveRedirect(
        status: status,
        location: location,
        seenOnboarding: seenOnboarding,
      );

  group('session still being checked', () {
    test('stays on splash', () {
      expect(redirect(AuthStatus.unknown, '/splash'), isNull);
    });

    test('everything else goes to splash', () {
      expect(redirect(AuthStatus.unknown, '/login'), '/splash');
      expect(redirect(AuthStatus.unknown, '/home'), '/splash');
    });
  });

  group('signed in', () {
    test('splash and auth screens go to home', () {
      for (final location in [
        '/splash',
        '/login',
        '/sign-up',
        '/forgot-password',
        '/onboarding',
      ]) {
        expect(redirect(AuthStatus.authenticated, location), '/home',
            reason: location);
      }
    });

    test('app screens stay put', () {
      for (final location in [
        '/home',
        '/profile',
        '/settings',
        '/change-password',
      ]) {
        expect(redirect(AuthStatus.authenticated, location), isNull,
            reason: location);
      }
    });
  });

  group('signed out, first launch', () {
    test('only onboarding is allowed', () {
      expect(
        redirect(AuthStatus.unauthenticated, '/onboarding',
            seenOnboarding: false),
        isNull,
      );
      for (final location in ['/splash', '/login', '/sign-up', '/home']) {
        expect(
          redirect(AuthStatus.unauthenticated, location, seenOnboarding: false),
          '/onboarding',
          reason: location,
        );
      }
    });
  });

  group('signed out, onboarding already seen', () {
    test('splash and onboarding go to login', () {
      expect(redirect(AuthStatus.unauthenticated, '/splash'), '/login');
      expect(redirect(AuthStatus.unauthenticated, '/onboarding'), '/login');
    });

    test('public screens stay put', () {
      for (final location in ['/login', '/sign-up', '/forgot-password']) {
        expect(redirect(AuthStatus.unauthenticated, location), isNull,
            reason: location);
      }
    });

    test('protected screens go to login', () {
      for (final location in [
        '/home',
        '/profile',
        '/settings',
        '/change-password',
      ]) {
        expect(redirect(AuthStatus.unauthenticated, location), '/login',
            reason: location);
      }
    });
  });

  test('following redirects always settles (no redirect loops)', () {
    const locations = [
      '/splash',
      '/login',
      '/sign-up',
      '/forgot-password',
      '/onboarding',
      '/home',
      '/profile',
      '/settings',
      '/change-password',
      '/does-not-exist',
    ];

    for (final status in AuthStatus.values) {
      for (final seen in [true, false]) {
        for (final start in locations) {
          var location = start;
          var hops = 0;
          while (true) {
            final next = redirect(status, location, seenOnboarding: seen);
            if (next == null) break;
            location = next;
            hops++;
            expect(
              hops,
              lessThanOrEqualTo(2),
              reason: 'loop for $status, seen=$seen, start=$start',
            );
          }
        }
      }
    }
  });
}
