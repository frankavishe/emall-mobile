# Implementation Plan: Foundation & Authentication

**Branch**: `001-foundation-auth` | **Date**: 2026-11-30 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-foundation-auth/spec.md`

## Summary

This phase builds the MangiMall mobile app foundation and the full account flow on top of the existing Django auth API.

**App foundation**
- Branded theme with light and dark modes.
- Dev, staging and prod environments.
- A shared HTTP client with typed errors and an offline banner.
- Explicit loading, empty and error states for screens.

**Account flow**
- Sign in, register as a customer or vendor, verify email by code, reset password, and view or edit the profile with an avatar.
- After sign-in, the user is routed by their list of roles. A vendor can switch between Seller mode and Shop mode.
- The access token is held in memory only. The refresh token is kept in OS secure storage.
- Refresh is single-flight: one refresh serves all requests that were waiting on it.

The backend needs one small, opt-in change: a mobile token mode (`X-Client: mobile`) that returns and accepts the refresh token in the JSON body. It is specified in [contracts/mobile-token-mode.md](./contracts/mobile-token-mode.md) and delivered as `emall/specs/009-mobile-token-auth`.

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44 (stable)

**Primary Dependencies**:
- Routing: go_router
- State: flutter_riverpod, riverpod_annotation and riverpod_generator
- Networking and models: dio, freezed and json_serializable (with build_runner)
- Device: flutter_secure_storage, image_picker, connectivity_plus
- Display: cached_network_image, intl

**Storage**: flutter_secure_storage (Android Keystore / iOS Keychain) holds only the refresh token. Nothing else is persisted in this phase.

**Testing**: flutter_test, mocktail and http_mock_adapter for unit and widget tests; integration_test for on-device flows. The backend side uses pytest (`emall/backend/tests/accounts`).

**Target Platform**: Android 6.0+ (minSdk 23, primary) and iOS 13+.

**Project Type**: Mobile app (client of the existing REST API in a separate repo).

**Performance Goals**:
- Cold start to the home screen in 3 s or less with a valid session (SC-001).
- 60 fps UI.

**Constraints**:
- Tokens and secrets never appear in logs (FR-006).
- Works over slow mobile data: 15 s connect and receive timeouts, plus retry UI.
- The backend API contract cannot change except through opt-in additions.

**Scale/Scope**: About 14 screens: splash, sign-in, register customer, register vendor, verify email, forgot password, reset password, three role homes, account, edit profile, admin-blocked, and customer tab placeholders.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Assessment | Status |
|---|---|---|
| I. Server Is the Authority | Route guards come from server-reported `roles` and are UX only. 401, 403 and 429 are handled on every request. No rider or admin registration. Shop status comes from the server. | PASS |
| II. Secure Token & Data Handling | Access token is in memory only. Refresh token is in flutter_secure_storage only. Refresh is single-flight because of rotation and blacklist. Logout blacklists on the server and wipes the device. A dev-only log interceptor redacts `Authorization`, `password`, `code`, `refresh` and `access`. | PASS, **conditional** on backend spec 009 (opt-in mobile token mode) and the emall constitution amendment v1.3.0 |
| III. Contract Fidelity | Models mirror `UserProfileSerializer`, `OwnShopBriefSerializer` and `ShopSerializer`. The only backend gap (mobile token mode) is recorded as backend spec 009, not worked around. | PASS |
| IV. Feature-First Clean Architecture | Layout is `lib/app`, `lib/core` and `lib/features/{auth,profile,shell}`. Data flows widget → notifier → repository → `ApiClient`. | PASS |
| V. Spec-Driven, Staged Delivery | Tasks will be grouped by user story and each is verified on the emulator against the local backend. | PASS |
| VI. Tanzania-First UX | Brand theme, an offline banner, timeouts and retry. Money and checkout are not in scope for this phase. | PASS |

**Post-design re-check (after Phase 1)**: PASS. The design adds no new violations, and Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/001-foundation-auth/
├── plan.md              # This file
├── research.md          # Phase 0 decisions
├── data-model.md        # Client models & state machine
├── quickstart.md        # Run + validation guide
├── contracts/
│   ├── backend-auth-api.md    # Endpoints the app consumes (mobile mode)
│   ├── mobile-token-mode.md   # Backend change contract (emall spec 009)
│   └── navigation.md          # Route map & guards (UI contract)
└── tasks.md             # Created by /speckit-tasks
```

### Source Code (repository root)

```text
lib/
├── main.dart                       # reads ENV dart-define, runs ProviderScope(App)
├── app/
│   ├── app.dart                    # MaterialApp.router, theme, offline banner overlay
│   ├── env.dart                    # Env {dev, staging, prod} → apiBaseUrl
│   ├── theme.dart                  # MangiMall light/dark ThemeData
│   ├── router.dart                 # go_router + redirect from authStateProvider
│   └── shells/
│       ├── customer_shell.dart     # bottom tabs: Home/Categories/Cart/Orders/Account
│       ├── vendor_shell.dart       # Seller home (shop status, locked tools) + Account
│       └── rider_shell.dart        # Rider home + Account
├── core/
│   ├── network/
│   │   ├── api_client.dart         # dio instance, base URL, X-Client: mobile, timeouts
│   │   ├── auth_interceptor.dart   # bearer header + single-flight refresh on 401
│   │   ├── redacting_log_interceptor.dart
│   │   └── api_exception.dart      # ApiException {status, detail, fieldErrors}
│   ├── storage/token_store.dart    # secure-storage wrapper (refresh token only)
│   ├── connectivity/connectivity_provider.dart
│   └── widgets/                    # AsyncView, OfflineBanner, PrimaryButton, AppTextField, BrandLogo
└── features/
    ├── auth/
    │   ├── data/ (auth_api.dart, auth_repository.dart, dto/*.dart)
    │   ├── domain/ (user_profile.dart, shop_summary.dart, auth_state.dart, app_mode.dart)
    │   └── presentation/ (splash, sign_in, register_customer, register_vendor,
    │                      verify_email, forgot_password, reset_password, admin_blocked screens;
    │                      auth_controller.dart)
    ├── profile/
    │   ├── data/profile_repository.dart
    │   └── presentation/ (account_screen, edit_profile_screen, avatar_picker)
    └── vendor_status/
        ├── data/vendor_shops_repository.dart
        └── presentation/vendor_home_screen.dart

test/
├── core/ (auth_interceptor_test, api_exception_test, token_store_test, redaction_test)
├── features/auth/ (auth_repository_test, auth_controller_test, sign_in_screen_test, ...)
└── app/router_redirect_test.dart
integration_test/
└── auth_flow_test.dart             # against local backend (dev env)

assets/brand/                       # mangimall-logo.png, mangimall-logo-light.png (from emall/frontend/public/brand)
```

**Structure Decision**: a single Flutter project at the repo root, with Android and iOS runners created by `flutter create`. Code is organized feature-first, as required by Constitution IV.

The backend change lives in the separate emall repo:
- `backend/apps/accounts/views.py` (`TokenResponseMixin` and the login, register, refresh and logout views)
- `backend/tests/accounts/test_mobile_token_mode.py`
- `.specify/memory/constitution.md` (amendment v1.3.0)
- `backend/.env.example`

## Backend Work (emall repo — spec `009-mobile-token-auth`)

Implemented as the first task group, because every mobile session flow depends on it:

1. Follow the Spec Kit flow in the emall repo, kept short: specify `009-mobile-token-auth` from [contracts/mobile-token-mode.md](./contracts/mobile-token-mode.md), then plan, then tasks.
2. Amend the emall constitution's Principle III to v1.3.0: "native mobile clients that identify themselves with `X-Client: mobile` MAY receive the refresh token in the response body and MUST store it in OS secure storage; web clients keep the httpOnly cookie."
3. Change `TokenResponseMixin` and the views as described in the contract. Add pytest coverage, and leave the existing cookie tests untouched so they show nothing regressed.
4. Dev config: add `10.0.2.2` to `ALLOWED_HOSTS` in `.env.example`, and document setting `AWS_S3_CUSTOM_DOMAIN=10.0.2.2:9000` (or the LAN IP) so avatar URLs load on the emulator.

## Complexity Tracking

No violations; nothing to justify.
