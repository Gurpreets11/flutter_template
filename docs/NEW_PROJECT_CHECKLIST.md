# New project checklist

1. **Create the repo** with "Use this template" on GitHub, then clone it.
2. **Rename** (commit first, then review `git diff`):
   ```
   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App" --dry-run
   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App"
   flutter clean && flutter pub get
   ```
3. **Pin core_package** to a tag in `pubspec.yaml` (`ref: v0.8.0`), never a branch.
4. **Brand it:** edit `lib/theme/app_palette.dart` (colors, gradients). Check button text contrast.
5. **Environments:** edit `env/dev.json`, `env/staging.json`, `env/prod.json` (API URL, flags).
   Run with `flutter run --dart-define-from-file=env/dev.json`.
6. **Auth:** set `USE_MOCK_AUTH=false`, implement `RemoteAuthRepository`, and return it from
   `authRepositoryProvider`.
7. **Crash reporting:** implement a `CrashReporter` (Crashlytics/Sentry) and pass it to
   `bootstrap(...)` in `main.dart`; set `ENABLE_CRASH_REPORTING=true` for staging/prod.
8. **Localization:** add strings to `lib/l10n/app_en.arb` (and other locales), then `flutter pub get`.
9. **App icon and splash:** replace assets, then run `flutter_launcher_icons` / `flutter_native_splash`
   if you have added them.
10. **Remove unused platforms** (`web/`, `windows/`) and demo screens you don't need.
11. **Signing:** create the Android keystore and iOS provisioning before the first release build.
12. **CI:** confirm `.github/workflows` runs `dart format`, `flutter analyze`, `flutter test`.
