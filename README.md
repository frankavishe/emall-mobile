# MangiMall Mobile

The Flutter app (Android and iOS) for MangiMall. One app serves the **Customer**, **Vendor** and **Rider** roles. Administrators use the web app, and the mobile app blocks them.

## Prerequisites

- Flutter 3.44 or newer (Dart `^3.12.2`).
- The Android SDK with an emulator, or Xcode for iOS.
- The backend repo `emall` (Django 5.1 + DRF) on a branch that has the **mobile token mode** (backend spec `009-mobile-token-auth`, currently the branch `feature/mobile-token-auth`). The app sends `X-Client: mobile` and needs the refresh token in the JSON body.

Run the backend so the emulator can reach it:

```sh
cd ../emall/backend
python manage.py runserver 0.0.0.0:8000
```

In dev, verification and password-reset codes print to the backend console.

## Setup

```sh
flutter pub get
dart run build_runner build -d   # Riverpod, freezed and json_serializable codegen
```

## Environments

The environment is chosen at build time with `--dart-define`:

| `ENV` | Base URL |
|---|---|
| `dev` (default) | `http://10.0.2.2:8000/api/` (Android emulator → host) |
| `staging` | `https://staging-api.mangimall.com/api/` |
| `prod` | `https://api.mangimall.com/api/` |

```sh
flutter run --dart-define=ENV=dev
# Physical phone on the same LAN:
flutter run --dart-define=ENV=dev --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/
```

API paths have **no trailing slash**. The request/response logger runs only in `dev`, and it redacts passwords, codes, tokens and phone numbers.

## Tests

```sh
flutter analyze
flutter test                                   # unit + widget tests (incl. a11y guidelines)
flutter test integration_test/auth_flow_test.dart --dart-define=ENV=dev
```

The integration test needs an emulator and the local backend running. It registers a throwaway `e2e+<timestamp>@example.com` customer.

## Layout

```
lib/
  app/        app widget, router (go_router), theme, env, role shells
  core/       network (dio, auth/retry interceptors), storage, shared widgets
  features/<feature>/{data,domain,presentation}
test/         mirrors lib/
integration_test/
specs/        Spec Kit feature specs (spec, plan, tasks, contracts, quickstart)
```

## Workflow

Development follows Spec Kit, one phase at a time (see `CLAUDE.md` for the phase list). Read `.specify/memory/constitution.md` before planning. The current feature is `specs/001-foundation-auth`, and its manual validation steps are in `quickstart.md`.
