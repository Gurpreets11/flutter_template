# New project checklist

1. **Create the repo** with "Use this template" on GitHub, then clone it.
2. **Rename** (commit first, then review `git diff`):
   ```
   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App" --dry-run
   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App"
   flutter clean && flutter pub get
   ```
3. **Pin core_package** to a tag in `pubspec.yaml` (`ref: v0.10.0` or newer), never a branch.
4. **Brand it:** edit `lib/theme/app_palette.dart` (colors, gradients) and `AppConstants` (name, support email,
   privacy and terms URLs). Check button text contrast.
5. **Icon and splash:** replace `assets/icon/app_icon.png`, `assets/icon/app_icon_foreground.png` and
   `assets/splash/splash_logo.png`, update the colors in the `flutter_native_splash` block of `pubspec.yaml` to match
   `AppPalette`, then run:
   ```
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```
   (Do this after renaming, because both tools write to the Android and iOS projects.)
6. **Environments:** edit `env/dev.json`, `env/staging.json`, `env/prod.json` (API URL, flags).
   Run with `flutter run --dart-define-from-file=env/dev.json`.
7. **Backend:** match your API to `docs/API_CONTRACT.md` (or adjust `api_constants.dart` and `auth_session.dart`), set
   `"USE_MOCK_AUTH": false`, and sign in against it. Token refresh and the session-expired notice already work.
   Build your own repositories on `apiClientProvider`.
8. **Crash reporting and analytics:** implement a `CrashReporter` (Crashlytics/Sentry) for `bootstrap(...)` and an
   `AnalyticsService` for `analyticsServiceProvider`; set `ENABLE_CRASH_REPORTING=true` for staging/prod.
9. **Localization:** add strings to `lib/l10n/app_en.arb` (and other locales), add new languages to `_languageNames`
   in `locale_controller.dart`, then `flutter gen-l10n`.
10. **Store listing:** set `AppConstants.iosAppStoreId` after the first App Store release so "Rate this app" works on iOS.
11. **Remove unused platforms** (`web/`, `windows/`) and demo content you don't need (home placeholder tiles, the
    demo update-check service).
12. **Format once:** `dart format lib test` so the CI format check starts green.
13. **Tests and CI:** run `flutter test`; keep `.github/workflows/ci.yml` (format, analyze, test, debug APK).
    Add a test for every new route and every new auth rule (`test/router_redirect_test.dart` shows how, and
    `test/remote_auth_service_test.dart` shows how to test against a scripted server).
14. **Signing:** create the Android keystore and iOS provisioning before the first release build.
