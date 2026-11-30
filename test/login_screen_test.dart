import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/providers/auth_provider.dart';
import 'package:flutter_template/features/auth/providers/auth_state.dart';
import 'package:flutter_template/features/auth/screens/login_screen.dart';
import 'package:flutter_template/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pumpLogin(WidgetTester tester) async {
    useLargeSurface(tester);
    await tester.pumpWidget(
      testApp(home: const LoginScreen(), overrides: await baseOverrides()),
    );
    await tester.pumpAndSettle();
  }

  Finder field(int index) => find.byType(TextFormField).at(index);

  testWidgets('submitting an empty form shows required errors', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text(l10n.signIn));
    await tester.pump();

    expect(find.text(l10n.errRequired), findsNWidgets(2));
  });

  testWidgets('an invalid email is rejected', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(field(0), 'not-an-email');
    await tester.enterText(field(1), 'password1');
    await tester.tap(find.text(l10n.signIn));
    await tester.pump();

    expect(find.text(l10n.errInvalidEmail), findsOneWidget);
  });

  testWidgets('a weak password is rejected', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(field(0), 'jane@example.com');
    await tester.enterText(field(1), 'abc');
    await tester.tap(find.text(l10n.signIn));
    await tester.pump();

    expect(find.text(l10n.errPasswordRules(8)), findsOneWidget);
  });

  testWidgets('valid credentials sign the user in', (tester) async {
    await pumpLogin(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    );

    await tester.enterText(field(0), 'jane@example.com');
    await tester.enterText(field(1), 'password1');
    await tester.tap(find.text(l10n.signIn));
    // The demo service waits 600 ms before answering.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(container.read(authProvider).status, AuthStatus.authenticated);
  });

  testWidgets('shows links to sign up and forgot password', (tester) async {
    await pumpLogin(tester);

    expect(find.text(l10n.forgotPassword), findsOneWidget);
    expect(find.text(l10n.signUp), findsOneWidget);
  });
}
