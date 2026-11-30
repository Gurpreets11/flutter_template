import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/core/rating/rate_app_service.dart';
import 'package:flutter_template/l10n/app_localizations_en.dart';
import 'package:flutter_template/shared/app_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/pump_app.dart';

class MockRateAppService extends Mock implements RateAppService {}

void main() {
  final l10n = AppLocalizationsEn();

  Widget page(String text) => Scaffold(body: Center(child: Text(text)));

  GoRouter buildRouter() => GoRouter(
        initialLocation: '/home',
        routes: [
          ShellRoute(
            builder: (context, state, child) => AppShell(child: child),
            routes: [
              GoRoute(path: '/home', builder: (_, __) => page('home-page')),
              GoRoute(
                path: '/profile',
                builder: (_, __) => page('profile-page'),
              ),
              GoRoute(
                path: '/settings',
                builder: (_, __) => page('settings-page'),
              ),
            ],
          ),
        ],
      );

  Future<void> pumpShell(WidgetTester tester) async {
    useLargeSurface(tester);
    final rateApp = MockRateAppService();
    when(() => rateApp.maybePrompt()).thenAnswer((_) async {});

    await tester.pumpWidget(
      testRouterApp(
        router: buildRouter(),
        overrides: [
          ...await baseOverrides(),
          rateAppServiceProvider.overrideWithValue(rateApp),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  // Not pumpAndSettle: that would also wait out (and dismiss) the hint
  // snackbar before the test can look at it.
  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('starts on the home tab', (tester) async {
    await pumpShell(tester);

    expect(find.text('home-page'), findsOneWidget);
  });

  testWidgets('every nav item opens its page', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('profile-page'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('settings-page'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('home-page'), findsOneWidget);
  });

  testWidgets('back on another tab returns to home', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await pressBack(tester);

    expect(find.text('home-page'), findsOneWidget);
  });

  testWidgets('back on home shows the exit hint first', (tester) async {
    await pumpShell(tester);

    await pressBack(tester);

    expect(find.text(l10n.pressBackAgainToExit), findsOneWidget);
    expect(find.text('home-page'), findsOneWidget);
  });

  testWidgets('a second back on home exits the app', (tester) async {
    await pumpShell(tester);
    var exited = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exited = true;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pressBack(tester);
    expect(exited, isFalse);

    await pressBack(tester);
    expect(exited, isTrue);
  });
}
