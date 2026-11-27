import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/config/app_env.dart';

/// Implement this for Firebase Crashlytics, Sentry, etc.
abstract class CrashReporter {
  Future<void> init();
  void recordError(Object error, StackTrace? stack, {bool fatal = false});
}

/// Default reporter: prints to the console in debug builds only.
class ConsoleCrashReporter implements CrashReporter {
  @override
  Future<void> init() async {}

  @override
  void recordError(Object error, StackTrace? stack, {bool fatal = false}) {
    debugPrint('[${fatal ? 'FATAL' : 'ERROR'}] $error');
    if (stack != null) debugPrint('$stack');
  }
}

/* Example: Firebase Crashlytics (after `flutterfire configure`)

class FirebaseCrashReporter implements CrashReporter {
  @override
  Future<void> init() => Firebase.initializeApp();

  @override
  void recordError(Object error, StackTrace? stack, {bool fatal = false}) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }
}
*/

/// Single entry point used by main(): initializes bindings, wires global
/// error handlers, then runs the app returned by [builder].
Future<void> bootstrap(
  FutureOr<Widget> Function() builder, {
  CrashReporter? reporter,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final crash = AppEnv.enableCrashReporting ? (reporter ?? ConsoleCrashReporter()) : ConsoleCrashReporter();
  await crash.init();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crash.recordError(details.exception, details.stack, fatal: true);
  };

  // Errors outside the Flutter framework (async gaps, isolates, platform code).
  PlatformDispatcher.instance.onError = (error, stack) {
    crash.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(await builder());
}
