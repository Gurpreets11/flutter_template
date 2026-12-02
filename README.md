# Flutter Template

A ready-to-use Flutter starter: splash, onboarding, sign-in, sign-up, password reset, home, profile and settings,
built on [`core_package`](https://github.com/Gurpreets11/core_package) (theming, networking, validators, shared
widgets). Click **Use this template** on GitHub, rename it, and start on your own features instead of the plumbing.

## What you get

- **Design:** pastel indigo/mint theme with gradients and subtle animation, light and dark mode, adjustable font size.
- **Auth:** sign-in, sign-up, forgot and change password, delete account, saved session, automatic token refresh,
  and a "session expired" notice. Works offline-first against a built-in demo, or against your REST API
  (see [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md)).
- **Navigation:** `go_router` with a tab shell (Home, Profile, Settings), a floating bottom bar, Android back handling
  (back goes to Home, press twice on Home to exit) and a styled 404 page.
- **Settings:** theme, font size, language (English and Spanish), notifications toggle, contact, privacy and terms
  links, rate the app, delete account, log out.
- **Resilience:** one offline banner for the whole app, `ensureOnline` checks before network actions, global error
  handling with a crash-reporter hook.
- **Localization:** every screen and form error is translated; add a language by dropping in an `.arb` file.
- **Environments:** dev, staging and prod configs via `--dart-define-from-file`.
- **Extras:** analytics wrapper (screen views and auth events), rate-the-app prompt, app icon and native splash setup.
- **Quality:** unit and widget tests, a CI workflow (format, analyze, test, debug APK) and a rename script.

## Quick start

```bash
# 1. Create your repo from this template on GitHub, clone it, then:
dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App"

# 2. Install and generate
flutter clean && flutter pub get
flutter gen-l10n

# 3. Run against the demo backend
flutter run --dart-define-from-file=env/dev.json
```
Sign in with any email and a password of at least 8 characters (letters and numbers) while `USE_MOCK_AUTH` is `true`.
Follow [`docs/NEW_PROJECT_CHECKLIST.md`](docs/NEW_PROJECT_CHECKLIST.md) for everything else (branding, icon, splash,
backend, store setup).

## Running it

| Task | Command |
|---|---|
| Run (dev, demo auth) | `flutter run --dart-define-from-file=env/dev.json` |
| Run against staging | `flutter run --dart-define-from-file=env/staging.json` |
| Release build | `flutter build apk --dart-define-from-file=env/prod.json` |
| Tests | `flutter test` |
| Format / analyze | `dart format lib test` / `flutter analyze` |
| Regenerate translations | `flutter gen-l10n` |
| App icon / native splash | `dart run flutter_launcher_icons` / `dart run flutter_native_splash:create` |

## Project structure

```
lib/
  main.dart                 entry point (calls bootstrap)
  app/                      app widget, router, providers, startup gates, bootstrap
  core/
    config/app_env.dart     flavor, API URL and flags from --dart-define
    constants/              app constants, API paths
    network/                Dio setup, token refresh, connectivity, ensureOnline
    analytics/  rating/  utils/
  features/
    auth/                   models, services (demo + REST), providers, screens
    onboarding/  home/  profile/  settings/
  shared/                   app shell (tabs), not-found screen, shared widgets
  theme/                    app_palette.dart (colors) and app_theme.dart
  l10n/                     app_en.arb, app_es.arb (+ generated code)
env/                        dev / staging / prod configuration
test/                       unit and widget tests, helpers and fakes
tool/rename_project.dart    renames the package, app id and display name
docs/                       checklist and API contract
```

## How it fits together

- **State:** Riverpod. `authProvider` holds the session state and every screen reacts to it.
- **Routing:** `app/router.dart`. The rules for who may see which screen live in `resolveRedirect()`, a pure function
  covered by `test/router_redirect_test.dart`.
- **Backend:** screens never call HTTP directly. They use `authProvider`, which uses an `AuthService`:
  `DemoAuthService` (no server) or `RemoteAuthService` (your API), chosen by `USE_MOCK_AUTH`.
  Build your own features the same way: a repository over `apiClientProvider`.
- **Errors:** repositories return `Result<T>` with a `Failure` instead of throwing; the server's own message is shown.
- **Design:** change colors in `lib/theme/app_palette.dart`; nothing else hardcodes a color.

## Make it yours

1. Brand it: `app_palette.dart`, `app_constants.dart` (name, support email, privacy and terms URLs).
2. Point it at your API: set `API_BASE_URL` and `USE_MOCK_AUTH` in `env/*.json`, adjust `api_constants.dart` if your
   paths differ.
3. Add a feature folder under `lib/features/`, a route in `router.dart`, and strings in the `.arb` files.
4. Plug in real crash reporting (`bootstrap.dart`) and analytics (`analytics_service.dart`).

## Good to know

- **Demo parts:** the demo auth service, the update-check service and the home placeholder tiles are examples to
  replace.
- **core_package:** pinned by tag in `pubspec.yaml`. Update the `ref:` to move to a newer version.
- **Tests:** every new route or auth rule should get a test; `test/helpers/` has the fakes (in-memory storage, fake
  connectivity, scripted `FakeServer`) that keep tests off the network and platform plugins.
