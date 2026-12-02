# Tasks: Foundation & Authentication

**Input**: Design documents from `/specs/001-foundation-auth/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: INCLUDED. The constitution's Quality Gates require unit tests for networking, auth and business logic, and widget tests for key screens. Within each story, write the tests first.

**Organization**: tasks are grouped by user story. Per Constitution V, each phase is one reviewable chunk and ends with a checkpoint that is verified on an emulator against the local backend.

## Format: `[ID] [P?] [Story] Description`
- **[P]**: can run in parallel (different files, no dependency on incomplete tasks)
- **[Story]**: US1–US7 from spec.md
- **Paths**:
  - Mobile repo paths are relative to `C:\Users\User\Desktop\emall mobile`.
  - Backend paths are prefixed `emall/` (`C:\Users\User\Desktop\emall`).

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: dependencies, assets, platform configuration and folder skeleton.

- [X] T001 Add dependencies to `pubspec.yaml`.
  - **dependencies**: flutter_riverpod, riverpod_annotation, go_router, dio, flutter_secure_storage, freezed_annotation, json_annotation, cached_network_image, image_picker, connectivity_plus, intl.
  - **dev_dependencies**: build_runner, riverpod_generator, freezed, json_serializable, mocktail, http_mock_adapter, integration_test (sdk), flutter_lints.
  - Declare `assets/brand/` under `flutter: assets:`.
  - Run `flutter pub get`.
- [X] T002 [P] Configure `analysis_options.yaml`: include flutter_lints, exclude `**/*.g.dart` and `**/*.freezed.dart`, and enable `prefer_const_constructors` and `avoid_print`.
- [X] T003 [P] Add `build.yaml` with json_serializable `field_rename: snake` and `explicit_to_json: true`.
- [X] T004 [P] Copy the logos into `assets/brand/`: `emall/frontend/public/brand/mangimall-logo.png` and `mangimall-logo-light.png`.
- [X] T005 [P] Android config:
  - Set `minSdk = 23` in `android/app/build.gradle.kts`.
  - Set app label "MangiMall" in `android/app/src/main/AndroidManifest.xml`.
  - Add `android:usesCleartextTraffic="true"` only in `android/app/src/debug/AndroidManifest.xml`.
- [X] T006 [P] iOS: add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` ("To set your profile photo") and `CFBundleDisplayName` "MangiMall" in `ios/Runner/Info.plist`. Set the platform to iOS 13 in `ios/Podfile`.
- [X] T007 Create the folder skeleton from plan.md:
  - `lib/app/shells/`
  - `lib/core/{network,storage,connectivity,widgets}/`
  - `lib/features/auth/{data/dto,domain,presentation}/`
  - `lib/features/profile/{data,presentation}/`
  - `lib/features/vendor_status/{data,presentation}/`
  - `test/{core,features/auth,features/profile,features/vendor_status,app}/`
  - `integration_test/`
  - Delete the counter demo in `lib/main.dart` and `test/widget_test.dart`.

**Checkpoint**: `flutter pub get` succeeds and `flutter analyze` is clean.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: the backend mobile token mode, plus the core layers that every story uses.

**⚠️ CRITICAL**: no user story checkpoint can pass until Phase 2a is merged into the local backend.

### Phase 2a: Backend mobile token mode (emall repo, spec `009-mobile-token-auth`)

- [X] T008 Create the backend spec files in `emall/specs/009-mobile-token-auth/`, derived from `specs/001-foundation-auth/contracts/mobile-token-mode.md`, as the emall constitution V workflow requires:
  - `spec.md`: problem, behavior table, acceptance
  - `plan.md`: short; Constitution Check against the v1.3.0 amendment; files touched
  - `tasks.md`
- [X] T009 Amend `emall/.specify/memory/constitution.md`:
  - Bump to **v1.3.0** and update the Sync Impact Report.
  - Add this to Principle III: "Native mobile clients identifying with `X-Client: mobile` MAY receive and send the refresh token in JSON bodies and MUST store it only in OS secure storage; browser clients MUST keep the httpOnly cookie."
  - Update Last Amended to 2026-11-30.
- [X] T010 [P] Write `emall/backend/tests/accounts/test_mobile_token_mode.py` with the 7 cases from contracts/mobile-token-mode.md, reusing `tests.factories.UserFactory` and the `api_client` fixture:
  1. login body has `refresh` and there is no cookie
  2. customer and vendor registration bodies have `refresh`
  3. refresh rotates the token, and reusing the old one returns 401
  4. refresh with no body returns 401
  5. logout blacklists the token
  6. the web cookie flow is unchanged
  7. a cookie with no body in mobile mode returns 401

  Confirm the tests fail first.
- [X] T011 Add helpers to `TokenResponseMixin` in `emall/backend/apps/accounts/views.py`:
  - `is_mobile_client(request)`: header `X-Client` lowercased equals `mobile`.
  - `attach_refresh(request, response, refresh)`: mobile puts `response.data["refresh"]`; web calls `set_refresh_cookie`.
  - `read_refresh(request)`: mobile reads `request.data.get("refresh")`; web reads the cookie.
- [X] T012 Use the helpers in `RegisterCustomerView`, `RegisterVendorView`, `LoginView`, `RefreshView` and `LogoutView` in `emall/backend/apps/accounts/views.py`. Only web calls `clear_refresh_cookie`. Update the module docstring (line 5) to mention mobile mode.
- [X] T013 [P] In `emall/backend/.env.example`, set `ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2` and add a comment about setting `AWS_S3_CUSTOM_DOMAIN` to a device-reachable host for avatars.
- [X] T014 Run `pytest tests/accounts` in `emall/backend`. All existing tests and the new ones must pass. Then run the curl check from quickstart.md §1 step 4.

### Phase 2b: Mobile core

- [X] T015 [P] Create `lib/app/env.dart`:
  - `enum Env {dev, staging, prod}` parsed from `String.fromEnvironment('ENV', defaultValue: 'dev')`.
  - `apiBaseUrl` overridable by `String.fromEnvironment('API_BASE_URL')`, with defaults: dev `http://10.0.2.2:8000/api/`, staging `https://staging-api.mangimall.com/api/` (`// TODO(confirm): staging host`), prod `https://api.mangimall.com/api/`.
- [X] T016 [P] Create `lib/app/theme.dart` with light and dark `ThemeData`:
  - colors: navy `#0f2a4a`, `#16344f`, `#24476b`; teal `#2dd4bf`, `#5eead4`, `#ccfbf1`; canvas `#f3f4f6`; ink `#0f172a`
  - status colors: pending `#f59e0b`, approved `#22c55e`, rejected `#ef4444`, exposed via a `ThemeExtension`
  - input and button radius 12, card radius 20
- [X] T017 [P] Write `test/core/api_exception_test.dart` for the R12 mappings:
  - `detail` becomes the message; field lists become `fieldErrors`
  - 401 maps to unauthorized, 403 to forbidden (keeping detail), 429 to throttled ("Too many attempts, please wait and try again.")
  - 5xx maps to "Something went wrong."
  - connectionError and timeout map to network
- [X] T018 [P] Implement `lib/core/network/api_exception.dart`: `ApiException{kind, statusCode, message, fieldErrors}` with kinds `network, timeout, unauthorized, forbidden, validation, throttled, server, unknown`, and `factory ApiException.fromDio(DioException)`.
- [X] T019 [P] Write `test/core/token_store_test.dart` with a mocked `FlutterSecureStorage`: read, write and clear of key `mm_refresh_token`.
- [X] T020 [P] Implement `lib/core/storage/token_store.dart`: `TokenStore` with `readRefresh()`, `writeRefresh(String)` and `clear()`. Android uses `encryptedSharedPreferences: true`. Provide it with a Riverpod provider.
- [X] T021 [P] Write `test/core/redaction_test.dart` asserting that `RedactingLogInterceptor` masks:
  - the `Authorization` header
  - the JSON keys `password`, `new_password`, `code`, `refresh`, `access`, `phone`, `msisdn`
  - and skips multipart bodies
- [X] T022 [P] Implement `lib/core/network/redacting_log_interceptor.dart`, logging via `debugPrint`. It is only added when `Env.dev`.
- [X] T023 Write `test/core/auth_interceptor_test.dart` using http_mock_adapter:
  - (a) the bearer header is attached
  - (b) three concurrent 401s trigger exactly ONE `POST auth/refresh` and all three retry with the new token
  - (c) the rotated refresh token is written before the waiters resume
  - (d) a failed refresh calls `onSessionEnded` and clears the store
  - (e) a 401 from `auth/*` endpoints never triggers a refresh
- [X] T024 Implement `lib/core/network/auth_interceptor.dart` as a `QueuedInterceptor`:
  - Holds the in-memory access token through `AccessTokenHolder`.
  - Has a single-flight `Completer<String?>` refresh that posts `{refresh}` on a separate bare `Dio`.
  - Retries the original request once, and calls `onSessionEnded` on failure.
  - Implements research R2. Must make T023 pass.
- [X] T025a [P] Write `test/core/retry_interceptor_test.dart`:
  - GET/HEAD requests that fail with connectionError or timeout are retried up to 2 times, with 0.5 s then 1.5 s backoff
  - POST/PATCH/PUT/DELETE are never retried
  - HTTP error responses (4xx/5xx) are never retried
- [X] T025b [P] Implement `lib/core/network/retry_interceptor.dart`: a `RetryInterceptor` that retries idempotent requests only (Constitution VI, "retry on idempotent requests"). It must make T025a pass.
- [X] T025 Implement `lib/core/network/api_client.dart`: a Riverpod provider building `Dio` with:
  - `baseUrl` = `Env.apiBaseUrl`
  - headers `X-Client: mobile` and `Accept: application/json`
  - connect and receive timeouts of 15 s
  - interceptors, in this order: `RetryInterceptor` (T025b), `AuthInterceptor`, and (dev only) `RedactingLogInterceptor`
  - plus `AccessTokenHolder` (an in-memory `String?`)
- [X] T026 [P] Implement `lib/core/connectivity/connectivity_provider.dart`: `isOfflineProvider` combines the `connectivity_plus` stream with request outcomes. It is set by an interceptor `onError` (connectionError or timeout) and cleared on any success (research R8).
- [X] T027 [P] Create shared widgets in `lib/core/widgets/`:
  - `offline_banner.dart`
  - `async_view.dart`: loading, empty and error-with-Retry states for an `AsyncValue`
  - `primary_button.dart`: shows a loading state and blocks double taps
  - `app_text_field.dart`: shows `errorText` from fieldErrors
  - `brand_logo.dart`: light or dark asset
- [X] T028 [P] Create the domain models with freezed and json_serializable in `lib/features/auth/domain/`, following data-model.md:
  - `user_role.dart`: `CUSTOMER|VENDOR|RIDER|ADMINISTRATOR|unknown`; an unknown value parses as `unknown`.
  - `shop_summary.dart`: `id int, name String, status ShopStatus PENDING|APPROVED|REJECTED, statusReason String?, businessType GOODS|SERVICES, logoUrl String?`.
  - `user_profile.dart`: `id int, name String "non-empty", email String "lowercase", phone String?, avatarUrl String?, role, roles List<UserRole> "routing source", isEmailVerified bool, shops List<ShopSummary> default [], dateJoined DateTime, lastLogin DateTime?`, with getters `isVendor`, `isRider`, `isAdmin`, `initials`. It ignores `admin_role`, `admin_role_label` and `permissions`.
- [X] T029 [P] Create `lib/features/auth/domain/auth_state.dart`, a sealed `AuthState` with `unknown`, `offlineRestore`, `unauthenticated(reason: none|sessionEnded|passwordReset|signedOut, prefillEmail?)`, `authenticated(UserProfile)` and `adminBlocked`. Also create `lib/features/auth/domain/app_mode.dart` (`seller|shopper`).
- [X] T030 [P] Write `test/features/auth/user_profile_test.dart`: parse the sample JSON from contracts/backend-auth-api.md; vendor roles give `isVendor`; a missing `shops` gives an empty list; an unknown role parses as `unknown`.
- [X] T031 Create `lib/features/auth/data/auth_api.dart`, a thin dio wrapper for endpoints 1–6 and 10–13 in contracts/backend-auth-api.md. Paths have no trailing slash. Requests use DTOs in `lib/features/auth/data/dto/`: `LoginRequest`, `RegisterCustomerRequest`, `RegisterVendorRequest`, `TokenResponse{access, refresh, user, shops?}`.
- [X] T032 Create `lib/features/auth/data/auth_repository.dart` with `login`, `registerCustomer`, `registerVendor`, `restoreSession`, `logout`, `me`, `requestVerification`, `confirmVerification`, `requestPasswordReset` and `confirmPasswordReset`. On success it stores tokens through `TokenStore` and `AccessTokenHolder`. It maps errors to `ApiException`. Bodies are filled in by the story tasks.
- [X] T033 Write `test/app/router_redirect_test.dart` with a table test of the redirect rules in contracts/navigation.md. Cover every `AuthState`, the roles `[CUSTOMER]`, `[CUSTOMER,VENDOR]`, `[RIDER]`, and both `AppMode`s.
- [X] T034 Implement `lib/app/router.dart`:
  - a go_router with every route from contracts/navigation.md, using placeholder screens for routes that don't exist yet
  - a `redirect` function that is pure and exported for T033
  - `refreshListenable` bridged from `authControllerProvider` and `appModeProvider`
- [X] T035 Implement `lib/app/app.dart` (`MaterialApp.router` with light and dark themes, `themeMode: system`, and the `OfflineBanner` overlay via `builder`) and `lib/main.dart` (`ProviderScope(child: App())`). Run `dart run build_runner build -d`.

**Checkpoint**: `flutter analyze` reports no issues, `flutter test` is green (T017, T019, T021, T023, T030, T033), and the app boots on the emulator to the splash or sign-in placeholder. Backend T014 is green.

---

## Phase 3: User Story 1 - Launch and sign in (Priority: P1) 🎯 MVP

**Goal**: a branded splash screen that restores the session, sign-in with email and password, routing to the right shell by role, and admins blocked.

**Independent Test**: quickstart V1–V4. Sign in as Customer, Vendor, Rider and Admin; each lands correctly.

### Tests for User Story 1

- [X] T036 [P] [US1] Write `test/features/auth/auth_controller_test.dart` with a mocked `AuthRepository`:
  - restore with no token gives `unauthenticated(none)`
  - restore OK gives `authenticated`
  - restore with a network error gives `offlineRestore`
  - restore with 401 gives `unauthenticated(sessionEnded)`
  - login with admin roles gives `adminBlocked` and calls logout and wipe
  - login with 401 gives `ApiException` "Invalid email or password."
  - login with 403 surfaces the blocked detail
- [X] T037 [P] [US1] Write `test/features/auth/sign_in_screen_test.dart`:
  - an empty or malformed email shows an inline error and makes no call
  - a generic 401 error is shown
  - the button shows loading and blocks double taps
  - the "Forgot password?" and "Create account" links navigate

### Implementation for User Story 1

- [X] T038 [US1] Implement `restoreSession()` in `lib/features/auth/data/auth_repository.dart` (read `TokenStore`, `POST auth/refresh` `{refresh}`, store the rotated token and access, then `GET auth/me`) and `login()` (endpoint 1: store `refresh`, set access, return `UserProfile`).
- [X] T039 [US1] Implement `lib/features/auth/presentation/auth_controller.dart`, a Riverpod codegen `AsyncNotifier<AuthState>`:
  - `build()` runs the restore transitions from data-model.md
  - `login(email, password)` goes to `adminBlocked` when the roles contain ADMINISTRATOR, after calling `repository.logout()` and wiping
  - `retryRestore()`
  - `appModeProvider` resets to `seller` for vendors on every sign-in
  - `refreshUser()` refetches `GET auth/me` and replaces the user in `authenticated(...)`, so the router re-evaluates roles. For example, a vendor whose shop access changed, or a user who has become an admin, goes to `adminBlocked`. A 401 ends the session through the interceptor (spec edge case "User role changes or account deactivated").
- [X] T040 [P] [US1] Create `lib/features/auth/presentation/splash_screen.dart`: brand logo and spinner. In the `offlineRestore` state it shows "You're offline" with a Retry button that calls `retryRestore()`.
- [X] T041 [US1] Create `lib/features/auth/presentation/sign_in_screen.dart`:
  - email and password fields (password visibility toggle)
  - client validation: email "basic x@y.z shape", password non-empty
  - a reason banner from the query (`sessionEnded`: "Your session has ended. Please sign in again."; `passwordReset`: "Password updated. Please sign in again.") and an `email` prefill
  - links to `/forgot-password` and `/register`
- [X] T042 [P] [US1] Create `lib/features/auth/presentation/admin_blocked_screen.dart` with the text "Administration is available on the MangiMall website" (mangimall.com) and a "Back to sign in" button.
- [X] T043 [P] [US1] Create the customer shell and the shared shell scaffold:
  - `lib/app/shells/shell_scaffold.dart`: a shared `ShellScaffold(body, navigationBar)` that every shell uses. Shell-wide banners are mounted here only.
  - `lib/app/shells/customer_shell.dart`: a `StatefulShellRoute` with a bottom NavigationBar for Home, Categories, Cart, Orders and Account.
  - The first four tabs are placeholder screens ("Coming soon") in `lib/app/shells/placeholder_tab.dart`.
- [X] T044 [P] [US1] Create `lib/app/shells/vendor_shell.dart` (Seller home and Account tabs) and `lib/app/shells/rider_shell.dart` (Rider home placeholder "Deliveries arrive in a later update" and Account tabs).
- [X] T045 [US1] Wire the real screens into `lib/app/router.dart`, replacing the placeholders for `/splash`, `/sign-in`, `/admin-blocked` and the three shells. Use a temporary minimal Account tab with a Sign out button; the full version comes in US7.

**Checkpoint**: T036 and T037 green; quickstart V1–V4 pass on the emulator.

---

## Phase 4: User Story 2 - Stay signed in securely (Priority: P1)

**Goal**: silent refresh, sessions that survive restarts, a clean session end, and server-side sign-out.

**Independent Test**: quickstart V5–V8.

### Tests for User Story 2

- [X] T046 [P] [US2] Extend `test/features/auth/auth_controller_test.dart`:
  - `onSessionEnded` from the interceptor gives `unauthenticated(sessionEnded)` and a wiped store
  - `signOut()` calls `auth/logout` with `{refresh}` then wipes, giving `unauthenticated(signedOut)`
  - `signOut()` with a network error still wipes and signs out

### Implementation for User Story 2

- [X] T047 [US2] Implement `logout()` in `lib/features/auth/data/auth_repository.dart`: POST `auth/logout` `{refresh}` and ignore any error, then always run `TokenStore.clear()` and clear `AccessTokenHolder`.
- [X] T048 [US2] Wire `AuthInterceptor.onSessionEnded` (in `lib/core/network/api_client.dart`) to `authControllerProvider.notifier.sessionEnded()`. Implement `sessionEnded()` and `signOut()` in `lib/features/auth/presentation/auth_controller.dart`.
- [X] T049 [US2] Add a sign-out confirm dialog (`lib/core/widgets/confirm_dialog.dart`) and use it from the Account tab.
- [X] T050 [US2] In `lib/app/app.dart`, add an `AppLifecycleListener`. On resume:
  - while in `offlineRestore`, call `retryRestore()`
  - while `authenticated`, call `refreshUser()` (T039)

**Checkpoint**: T046 green. V5 (with backend `ACCESS_TOKEN_LIFETIME_MINUTES=1`: exactly one `/auth/refresh` appears in the server log) and V6–V8 pass.

---

## Phase 5: User Story 3 - Register as a customer (Priority: P2)

**Goal**: create a customer account, sign in automatically, and prompt for email verification.

**Independent Test**: quickstart V9–V10.

### Tests for User Story 3

- [X] T051 [P] [US3] Write `test/features/auth/register_customer_screen_test.dart`:
  - server field errors on `email` and `password` show under the fields
  - client validation: name "trimmed, non-empty, ≤255"; password "≥8 chars client-side"
  - on success, the controller becomes authenticated

### Implementation for User Story 3

- [X] T052 [US3] Implement `registerCustomer()` in `lib/features/auth/data/auth_repository.dart` (endpoint 2: store tokens, return the user) and `registerCustomer()` in `lib/features/auth/presentation/auth_controller.dart`.
- [X] T053 [P] [US3] Create `lib/features/auth/presentation/register_choice_screen.dart` with exactly two options, "Shop on MangiMall" (Customer) and "Sell on MangiMall" (Vendor). There is NO rider option (FR-020).
- [X] T054 [US3] Create `lib/features/auth/presentation/register_customer_screen.dart`: name, email and password fields with fieldErrors mapping and a link to sign in.
- [X] T055 [US3] Create `lib/core/widgets/verify_email_banner.dart`:
  - shown while `!user.isEmailVerified`
  - links to `/verify-email`
  - can be hidden for the current app session via `verifyBannerDismissedProvider`

  Mount it once in `lib/app/shells/shell_scaffold.dart`, the only shell file this task touches.

**Checkpoint**: T051 green; V9–V10 pass.

---

## Phase 6: User Story 4 - Register as a vendor (Priority: P2)

**Goal**: vendor registration with shop name and business type; the Seller home shows shop status and the tools stay locked until approval; vendors can switch between Seller and Shop modes.

**Independent Test**: quickstart V11–V13 and V19.

### Tests for User Story 4

- [X] T056 [P] [US4] Write `test/features/vendor_status/vendor_home_screen_test.dart`:
  - PENDING shows "Pending approval" and locked tools with "Your shop is awaiting approval by MangiMall."
  - REJECTED shows the `statusReason`
  - one APPROVED shop among several unlocks the tools
  - pull-to-refresh refetches
- [X] T057 [P] [US4] Write `test/features/auth/register_vendor_screen_test.dart`: the business type defaults to Goods; a `shop_name` field error is shown; a 200 response shows "Your shop was added to your existing account."

### Implementation for User Story 4

- [X] T058 [US4] Implement `registerVendor()` in `lib/features/auth/data/auth_repository.dart` (endpoint 3: body `{name, email, password, shop_name, business_type}`; 201 is new, 200 is an upgrade) and in `lib/features/auth/presentation/auth_controller.dart`, returning a `wasUpgrade` flag.
- [X] T059 [US4] Create `lib/features/auth/presentation/register_vendor_screen.dart`: name, email, password, shop name ("trimmed, non-empty, ≤255") and a business type segmented control (Goods/Services).
- [X] T060 [P] [US4] Create `lib/features/vendor_status/data/vendor_shops_repository.dart`: `GET vendor/shops`, a **non-paginated** list mapped to `List<ShopSummary>`. A 403 returns an empty list.
- [X] T061 [US4] Create `lib/features/vendor_status/presentation/vendor_home_screen.dart`:
  - a `vendorShopsProvider` with `AsyncView`
  - a shop card with a status chip in the status colors and the rejection reason
  - a "Seller tools" section (Products, Orders, Earnings, shown disabled with a lock) that unlocks only when any shop is APPROVED; the tools themselves arrive in Phase 006
  - `RefreshIndicator`, plus a refetch on `AppLifecycleState.resumed`
- [X] T062 [US4] Implement the Seller/Shop mode switch:
  - Add `appModeProvider` in `lib/features/auth/presentation/app_mode_provider.dart`.
  - Add `ModeSwitchTile` in `lib/features/auth/presentation/mode_switch_tile.dart`. It shows "Switch to shopping" in seller mode and "Switch to selling" in shopper mode, and is rendered only when `isVendor`.
  - Update the redirect in `lib/app/router.dart`.
  - Until T072 lands, show the tile inside the temporary Account tab from T045. Do NOT edit the shell files.

**Checkpoint**: T056 and T057 green; V11–V13 and V19 pass.

---

## Phase 7: User Story 5 - Verify email with a 6-digit code (Priority: P2)

**Goal**: enter or resend the code; generic errors; "already verified" counts as success.

**Independent Test**: quickstart V14.

### Tests for User Story 5

- [X] T063 [P] [US5] Write `test/features/auth/verify_email_screen_test.dart`:
  - the code accepts "exactly 6 digits" only
  - a 400 shows "This code is invalid or has expired."
  - "Email already verified." is shown as success
  - Resend is disabled for 60 s with a countdown
  - a 429 shows the throttled message

### Implementation for User Story 5

- [X] T064 [US5] Implement `requestVerification()` (endpoint 10) and `confirmVerification(email, code)` (endpoint 11) in `lib/features/auth/data/auth_repository.dart`. On success, refetch `me` and update the authenticated user in `auth_controller.dart`.
- [X] T065 [US5] Create `lib/features/auth/presentation/verify_email_screen.dart`: a 6-digit numeric field with paste support, Verify, and Resend with a 60 s countdown. On success it shows "Email verified" and returns, and the banner disappears.

**Checkpoint**: T063 green; V14 passes.

---

## Phase 8: User Story 6 - Reset a forgotten password (Priority: P3)

**Goal**: request a code (the same message for any email), then enter the code and a new password and return to sign-in with the email pre-filled.

**Independent Test**: quickstart V15, and V7 for other devices.

### Tests for User Story 6

- [X] T066 [P] [US6] Write `test/features/auth/password_reset_test.dart`:
  - the request always shows "If that email is registered, a reset code has been sent."
  - the confirm step maps a 400 detail and a `new_password` field error
  - on success, it routes to `/sign-in?reason=passwordReset&email=...`

### Implementation for User Story 6

- [X] T067 [US6] Implement `requestPasswordReset(email)` (endpoint 12) and `confirmPasswordReset(email, code, newPassword)` (endpoint 13) in `lib/features/auth/data/auth_repository.dart`.
- [X] T068 [P] [US6] Create `lib/features/auth/presentation/forgot_password_screen.dart` (email, then a confirmation message, then a button to `/reset-password?email=`) and `lib/features/auth/presentation/reset_password_screen.dart` (code of "exactly 6 digits", new password, confirm password).

**Checkpoint**: T066 green; V15 passes.

---

## Phase 9: User Story 7 - View and edit profile (Priority: P3)

**Goal**: an Account screen with profile details and the vendor's shops; edit name and phone; set or remove an avatar.

**Independent Test**: quickstart V16.

### Tests for User Story 7

- [X] T069 [P] [US7] Write `test/features/profile/profile_repository_test.dart`: `PATCH auth/me` `{name, phone}`; `PUT auth/me/avatar` sends multipart field `avatar`; `DELETE auth/me/avatar`; a 400 `avatar` size error is surfaced.
- [X] T070 [P] [US7] Write `test/features/profile/account_screen_test.dart`: shows name, email, role label, verification status, and avatar or initials; vendors see the shops list with statuses; an empty name is rejected on edit.

### Implementation for User Story 7

- [X] T071 [US7] Create `lib/features/profile/data/profile_repository.dart` (endpoints 7–9, multipart via `FormData`). After each call it updates the user in `authControllerProvider`.
- [X] T072 [US7] Create `lib/features/profile/presentation/account_screen.dart`:
  - header with avatar (`CachedNetworkImage`, initials fallback), name and email
  - role and verification rows (link to verify)
  - vendor shops list
  - an embedded `ModeSwitchTile` (from T062)
  - Edit profile and Sign out actions

  Use it as the Account tab in all three shells.
- [X] T073 [US7] Create `lib/features/profile/presentation/edit_profile_screen.dart` (name "trimmed, non-empty, ≤255" and optional phone, with fieldErrors) and `lib/features/profile/presentation/avatar_picker.dart`:
  - a bottom sheet with Camera, Gallery and Remove options
  - `image_picker` with `maxWidth: 1024, imageQuality: 85`
  - on upload failure, keep the old photo and show an error with Retry
  - on permission denial, show an explanation dialog with an "Open settings" action

**Checkpoint**: T069 and T070 green; V16 passes.

---

## Phase 10: Polish & Cross-Cutting Concerns

- [X] T074 [P] Dark-mode and accessibility pass across `lib/features/**/presentation/` and `lib/app/shells/`:
  - tap targets ≥48dp
  - `Semantics`/`tooltip` on icon-only buttons
  - text scale 1.3 without overflow
  - contrast checked in both themes
- [X] T075 [P] Map 429 throttling to the friendly message on every auth form (FR-036), and handle the blocked-account 403 on sign-in. Verify in `lib/core/network/api_exception.dart` usages.
- [X] T076 Write `integration_test/auth_flow_test.dart` against the local dev backend. It registers a customer with a unique email, signs out, signs in, restarts the app via a fresh `ProviderScope` while keeping the stored token, and expects the home screen.
- [X] T077 Run the log audit (quickstart V20): `adb logcat` during the full flow shows no passwords, codes or tokens. Fix any leak.
- [ ] T078 Run the full quickstart.md validation (V1–V21), `flutter analyze` and `flutter test`, and measure:
  - **SC-001**: time the cold start to home for V6 on a `--profile` build. It must be 3 s or less.
  - **SC-003**: a 1-hour session with backend `ACCESS_TOKEN_LIFETIME_MINUTES=1` must have zero unexpected sign-outs.

  Record all results in `specs/001-foundation-auth/checklists/validation.md`.
- [X] T079 [P] Update `README.md` with setup, the `--dart-define` environments, the backend prerequisites (spec 009) and the test commands.
- [ ] T080 Commit the mobile repo (branch `001-foundation-auth`) and the backend changes (branch `feature/mobile-token-auth` in emall, already pushed at `1c3b412`), with the attribution trailer.

---

## Dependencies & Execution Order

### Phase Dependencies
- **Setup (Phase 1)** has no dependencies.
- **Foundational (Phase 2)** depends on Setup. 2a (backend) and 2b (mobile core) can proceed in parallel, but **both** must be done before any story checkpoint.
- **US1 (Phase 3)** depends on Phase 2. It is the MVP entry point.
- **US2 (Phase 4)** depends on US1 (controller and sign-in exist).
- **US3, US4 and US5 (Phases 5–7)** depend on US2 and are independent of each other.
- **US6 (Phase 8)** depends on US1 (sign-in prefill) and is independent of US3–US5.
- **US7 (Phase 9)** depends on US2 (sign-out) and reuses the T062 mode switch if US4 is done; otherwise the switch is added later.
- **Polish (Phase 10)** depends on all the stories.

### Within Each Story
Tests (written first, and failing) → repository methods → controller → screens → router wiring → checkpoint on the emulator.

### Parallel Opportunities
- **Setup**: T002–T006 together.
- **Backend vs mobile**: T008–T014 can run alongside T015–T035.
- **Phase 2b**: T015, T016, T017/T018, T025a/T025b, T019/T020, T021/T022, T026, T027, T028, T029, T030 are all different files.
- **Across stories**: US3, US4 and US5 in parallel after US2; US6 alongside them.

## Parallel Example: Phase 2b
```text
Task: "T017 api_exception_test.dart" + "T018 api_exception.dart"
Task: "T019 token_store_test.dart"   + "T020 token_store.dart"
Task: "T028 domain models (freezed)"
Task: "T016 theme.dart"
```

## Parallel Example: User Story 4
```text
Task: "T056 vendor_home_screen_test.dart"
Task: "T057 register_vendor_screen_test.dart"
Task: "T060 vendor_shops_repository.dart"
```

## Implementation Strategy

### MVP First (US1 + US2)
1. Phase 1 Setup.
2. Phase 2, the backend 009 change plus the mobile core. Stop and review.
3. Phase 3, US1. Stop and review on the emulator (V1–V4).
4. Phase 4, US2. Stop and review (V5–V8). **The MVP is a secure sign-in for all roles.**

### Incremental Delivery
5. US3, then US4, then US5. Each is a reviewed chunk.
6. US6, then US7.
7. Polish, full quickstart, commit.

Each phase is one reviewable chunk (Constitution V). Do not start the next phase until the current checkpoint has passed on a running emulator against the local backend.

## Requirement Traceability (summary)
| Requirements | Tasks |
|---|---|
| FR-001 | T040 |
| FR-002 | T015 |
| FR-003 | T016, T074 |
| FR-004 | T027 |
| FR-005 | T026, T027 |
| FR-006 | T021, T022, T077 |
| FR-007 | T018 |
| FR-008–011 | T036–T045 |
| FR-012–017 | T023, T024, T046–T050 |
| FR-018–022 | T051–T059 |
| FR-023–025 | T055, T063–T065 |
| FR-026–028 | T066–T068 |
| FR-029–031 | T056, T060, T061 |
| FR-032–035 | T069–T073 |
| FR-036 | T017, T075 |
