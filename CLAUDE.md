# MangiMall Mobile

Flutter app (Android + iOS) for MangiMall. One app serves the Customer, Vendor and Rider roles; admins use the web app.

- **Constitution:** `.specify/memory/constitution.md`. Read it before planning.
- **Workflow:** Spec Kit, one phase at a time: `/speckit-specify` → `/speckit-clarify` → `/speckit-plan` → `/speckit-tasks` → `/speckit-analyze` → `/speckit-implement`. Implement in reviewable chunks.

## Backend (separate repo)
- **Repo:** `C:\Users\User\Desktop\emall`. It is Django 5.1 + DRF with JWT; the API lives under `/api/`, with **no trailing slashes**.
- **API contracts:** `emall/specs/*/contracts/*.md`. Serializers are in `emall/backend/apps/*/serializers.py`.
- **Dev base URL:** `http://10.0.2.2:8000/api/` from the Android emulator. Run the backend with `runserver 0.0.0.0:8000`.
- **Prod base URL:** `https://api.mangimall.com/api/`.
- **Auth:** the access token expires after 15 minutes. The refresh token rotates and is blacklisted after use. The mobile app uses the opt-in `X-Client: mobile` mode (backend spec `009-mobile-token-auth`).
- **Guest cart:** the `emall_guest_cart` cookie, which needs a cookie jar.
- **Realtime:** WebSocket at `/ws/`. Authenticate with `{"type":"auth","token":"<access>"}`.
- **Payments:** AzamPay mobile money, COD and Lipa Namba. Poll `payment-status` for the result.

## Stack
Riverpod (codegen), go_router, dio, freezed/json_serializable, flutter_secure_storage. Code layout is `lib/core`, `lib/app` and `lib/features/<f>/{data,domain,presentation}`.

## Phases
| Phase | Scope |
|---|---|
| 001 | foundation + auth |
| 002 | catalog |
| 003 | cart + checkout |
| 004 | orders + tracking |
| 005 | service bookings |
| 006 | vendor |
| 007 | rider |
| 008 | notifications, polish and release |

## Current feature
`specs/001-foundation-auth`. Read these before working on it:
- `plan.md`
- `research.md`
- `data-model.md`
- `contracts/`
- `quickstart.md`

Phase 001 depends on backend spec `emall/specs/009-mobile-token-auth` (see `contracts/mobile-token-mode.md`).

Vendors are stored as role CUSTOMER with `roles` set to `[CUSTOMER, VENDOR]`. Route on `roles`, not on `role`.

## Commands
- `flutter pub get`
- `dart run build_runner build -d`
- `flutter analyze`
- `flutter test`
- `flutter run --dart-define=ENV=dev`
