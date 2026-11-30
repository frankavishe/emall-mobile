# Research: Foundation & Authentication

All Technical Context items were resolved. Decisions are grounded in the backend code at `emall/backend/apps/accounts/` (as of 2026-11-30).

## R1. Refresh-token transport for a native app
- **Decision**: add an opt-in backend **mobile token mode**. When a request carries the header `X-Client: mobile`:
  - `login` and `register/*` return `refresh` in the JSON body (alongside `access`) and set no cookie.
  - `refresh` reads `{"refresh": "..."}` from the body and returns `{access, refresh}`. The refresh token is rotated and the old one is blacklisted.
  - `logout` reads `{"refresh": "..."}` from the body and blacklists it.

  Web behavior (cookie only) is unchanged.
- **Rationale**: the single `TokenResponseMixin` (`views.py` L60–87) already centralizes cookie handling, so the change is small and auditable. Body tokens plus OS secure storage is the standard native pattern. On a phone, cookie jars are just another storage layer, and a weaker one, because persistent cookie jars are plain files.
- **Alternatives considered**:
  - **Persistent cookie jar (`dio_cookie_manager` + `PersistCookieJar`)**: needs no backend change. Rejected because the cookie path `/api/auth/` and `Secure=not DEBUG` add fragility, and the jar file is not encrypted.
  - **Long-lived access token**: rejected because it weakens security.

## R2. Single-flight refresh with rotation and blacklist
- **Decision**: use a dio `QueuedInterceptor` (`AuthInterceptor`).
  - **On each request**, attach `Authorization: Bearer <access>` from the in-memory session.
  - **On a 401** from any endpoint other than `/auth/*`:
    1. Hold a single `Completer<String?>`. If one is already in flight, await it.
    2. Otherwise read the refresh token from `TokenStore` and POST `auth/refresh` on a separate bare dio instance, so this interceptor does not run on it.
    3. Store the new refresh token *before* releasing the waiters.
    4. Retry the original request once.
  - **If the refresh fails**, clear the session and emit `AuthState.unauthenticated(reason: sessionEnded)`.
- **Rationale**: the backend uses `ROTATE_REFRESH_TOKENS` plus `BLACKLIST_AFTER_ROTATION`. Two parallel refreshes would blacklist each other and sign the user out (spec US2, scenario 2).
- **Alternatives considered**:
  - **Proactive timer refresh at about 14 minutes**: rejected as the primary mechanism, because timers are unreliable when the app is in the background. It could be added later as an optimization.

## R3. Session restore at launch
- **Decision**: the splash screen reads the stored refresh token.
  - **No token**: go to sign-in.
  - **Token present**: call `auth/refresh`, then `GET auth/me`, then route by roles.
  - **Network error, with a token present**: show an "offline" splash state with Retry, and keep the token. Do not sign the user out (spec edge case).
  - **401**: wipe and go to sign-in with the message "Your session has ended."
- **Rationale**: it meets SC-001 (two requests) and never loses a session because of being offline.

## R4. Role routing and multi-role users
- **Decision**: route on `user.roles`, a list:
  - `ADMINISTRATOR`: the AdminBlocked screen. The refresh token is blacklisted via logout and wiped.
  - `RIDER`: the Rider shell.
  - Contains `VENDOR`: the Vendor (Seller) shell by default, with a "Switch to shopping" action in Account that moves to the Customer shell, and back again.
  - Otherwise: the Customer shell.

  The active mode is kept in memory (`appModeProvider`) and resets on each launch.
- **Rationale**: the backend stores a vendor as `role=CUSTOMER, is_vendor=True` and reports `roles=[CUSTOMER, VENDOR]` (`models.py` ~L88). Every vendor can also shop.
- **Spec impact**: FR-010 is clarified as "route by server-reported roles; vendors may switch between Seller and Shop modes" (spec amended).

## R5. Vendor registration details
- **Decision**: the form has name, email, password, shop name, and a business type picker (**Goods** or **Services**, default Goods).
  - A response of `201` means a new account.
  - A response of `200` means an existing customer account was upgraded (same email and correct password). Show "Your shop was added to your existing account."
  - Field errors are returned on `email`, `shop_name` and `password`.
- **Rationale**: this matches `RegisterVendorSerializer`. FR-019 is amended to include the business type.

## R6. Shop status with rejection reason
- **Decision**: the Vendor home loads `GET /api/vendor/shops`. It returns `ShopSerializer`, which includes `status` and `status_reason`, so it is the source of shop status. `GET /me` `shops` is used only for the Account summary.
  - The list is refreshed on `AppLifecycleState.resumed` and on pull-to-refresh.
  - Vendor tools are locked unless at least one shop is `APPROVED`.
- **Rationale**: `OwnShopBriefSerializer` omits `status_reason`.

## R7. Environments
- **Decision**: a single `main.dart` reads `--dart-define=ENV=dev|staging|prod` (default `dev`). An optional `--dart-define=API_BASE_URL=` overrides it, for example with a LAN IP on a physical device.

  | Environment | Base URL |
  |---|---|
  | dev | `http://10.0.2.2:8000/api/` |
  | staging | `https://staging-api.mangimall.com/api/` (placeholder, confirm when staging exists) |
  | prod | `https://api.mangimall.com/api/` |

  Android cleartext HTTP is allowed only in the debug build, via `android/app/src/debug/AndroidManifest.xml` `usesCleartextTraffic`.
- **Alternatives considered**:
  - **Gradle/Xcode flavors**: rejected for now (YAGNI). They can be added in Phase 008 if separate app IDs are needed.

## R8. Offline detection
- **Decision**: `connectivity_plus` stream combined with request outcomes. `DioExceptionType.connectionError` or a timeout marks the app offline until the next success or a connectivity change. A global `OfflineBanner` sits above the router.
- **Rationale**: connectivity_plus alone reports "wifi" even when there is no internet.

## R9. Logging and redaction
- **Decision**: a `RedactingLogInterceptor` is added only when `env == dev`.
  - It masks the `Authorization` header.
  - It masks the JSON keys `password`, `new_password`, `code`, `refresh`, `access` and `phone`/`msisdn`.
  - It never logs multipart bodies.

  No logging interceptor runs in staging or prod. A unit test asserts the redaction (SC-006).

## R10. Avatar upload
- **Decision**: use `image_picker` (camera or gallery) with `maxWidth: 1024` and `imageQuality: 85`, then upload the file as multipart field `avatar` via `PUT auth/me/avatar`.
  - The backend size limit error is shown inline.
  - Permission denial shows an explanation and an "Open settings" action (`permission_handler` is not needed; image_picker surfaces the denial).
- **Platform setup**: iOS `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`. Android needs no storage permission on modern APIs, thanks to the photo picker.

## R11. State and navigation wiring
- **Decision**:
  - A Riverpod (codegen) `AuthController` (`AsyncNotifier<AuthState>`) is the single source of truth.
  - The go_router `redirect` reads `authStateProvider` and `appModeProvider`, with `refreshListenable` bridged from the provider.
  - Form screens use local `StatefulWidget` controllers plus notifier calls, with no form library.

## R12. Errors
- **Decision**: `ApiException.fromDio` maps responses as follows:

  | Response | Mapping |
  |---|---|
  | `{"detail": "..."}` | message |
  | `{"field": ["msg", ...]}` | `fieldErrors` |
  | `429` | the friendly "Too many attempts, please wait and try again." |
  | `5xx` | "Something went wrong." |
  | connection or timeout | offline |

  Screens show field errors under their inputs and the general message in a banner or snackbar. A `403` at login shows the server's "blocked" detail.

## R13. Brand assets
- **Decision**: copy `emall/frontend/public/brand/mangimall-logo.png` and `mangimall-logo-light.png` into `assets/brand/`. Colors come from `emall/frontend/src/app/globals.css`:

  | Use | Colors |
  |---|---|
  | Navy | `#0f2a4a`, `#16344f`, `#24476b` |
  | Teal | `#2dd4bf`, `#5eead4`, `#ccfbf1` |
  | Canvas | `#f3f4f6` |
  | Ink | `#0f172a` |
  | Status | pending `#f59e0b`, delivered or approved `#22c55e`, cancelled or rejected `#ef4444` |

  Control radius is 12 and card radius is 20. The font is the system default for this phase; Geist can be added later.
