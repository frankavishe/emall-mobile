# Research: Product Catalog (Phase 0)

There were no open questions left in the spec (see Clarifications, 2026-12-14). Each decision below follows the Decision / Rationale / Alternatives format.

## R1. A public HTTP client for catalog calls

- **Decision**: add a `publicApiClient` provider next to `apiClient` in `lib/core/network/api_client.dart`. It uses the same `apiBaseOptions()` (mobile headers, 15 s timeouts) and the interceptors **Retry → Connectivity → (dev) RedactingLog**, but **no `AuthInterceptor`**. Every `/api/catalog/*` call goes through it.
- **Rationale**:
  - DRF's JWT authentication rejects an invalid or expired bearer token with `401` even on `AllowAny` views. Through `apiClient` that would trigger a refresh. If the refresh failed, `onSessionEnded` would sign the user out in the middle of browsing.
  - FR-001 says the catalog must never require or attach a session.
  - The responses are the same for every caller, so there's nothing to gain from sending the token.
- **Alternatives considered**:
  - Use `apiClient` and skip the refresh for catalog paths: more special cases inside the security-critical interceptor.
  - Use `bareDio`: it has no retry and no connectivity tracking, so the offline banner would never show for catalog calls.

## R2. Guest access and navigation

- **Decision**:
  - Change navigation rule 3. `AuthUnauthenticated` may stay on the public routes: the public auth routes, `/shop/home|categories|cart|orders|account`, `/search`, `/categories/:slug`, `/products/:id`, `/shops` and `/shops/:id`. Any other path goes to `/shop/home`.
  - If the reason is `sessionEnded` or `passwordReset`, the user is still sent to `/sign-in?reason=…`, so the phase-001 message shows (V7). The Sign in screen gains a "Browse without signing in" action that resets the reason to `none` (`AuthController.continueAsGuest()`, like `backToSignIn`). After that, the guest rules apply.
  - Guest Cart, Orders and Account render `SignInPrompt`, which pushes `/sign-in?from=/shop/orders`.
  - Rule 4 gets an extra step: when an authenticated user is on a public auth route with a `from` parameter that `_fits` them, they go to `from`. Otherwise they go to `homeFor`.
  - Catalog detail routes (`/products/:id`, `/shops/:id`, `/shops`, `/search`, `/categories/:slug`) are top-level routes pushed above the shell. For authenticated users they "fit" customers and vendors in Shop mode. Riders and vendors in Seller mode are redirected to their home.
- **Rationale**: it keeps `authRedirect` a pure, table-testable function (as in phase 001). It satisfies FR-001, US1 scenario 7 and the "same 5 tabs" clarification, and it doesn't break V7.
- **Alternatives considered**:
  - A separate guest shell: rejected in clarification.
  - An "anonymous" `AuthState` variant: an unnecessary change to the state machine, because `AuthUnauthenticated` already means "no session".

## R3. Paged lists

- **Decision**:
  - The `PagedProducts` notifier is a codegen `AsyncNotifier` family keyed by a freezed `ProductQuery`. Its state is `Paged<ProductSummary>{items, nextPage, total, loadingMore, moreError}`.
  - `loadMore()` is single-flight (it ignores calls while one is in flight or when `nextPage == null`) and appends while dropping ids it already has.
  - `refresh()` reloads page 1, and the grid stays visible while it does (`skipLoadingOnRefresh`).
  - The grid triggers `loadMore` when it is within 600 px of the end.
  - `PagedShops` has the same shape and is keyed by the shop search string.
- **Rationale**: the backend uses page-number pagination ordered `-created_at`, so new items can shift pages; de-duplicating by id covers the "no duplicates" requirement (SC-002). A family keyed by query gives each listing (Home, category, search, shop) independent and cacheable state.
- **Alternatives considered**: the `infinite_scroll_pagination` package. That's an extra dependency with its own controller model, which fits Riverpod poorly.

## R4. Debounced search and stale responses

- **Decision**:
  - `SearchController` holds the text and the filters. A 400 ms `Timer` debounces typing.
  - Each committed query becomes a `ProductQuery`, and the results come from `pagedProductsProvider(query)`. Because state is keyed by query, an older response can't overwrite a newer query.
  - When the debounced query changes, `CatalogApi` receives a `CancelToken`, and the previous query's in-flight request is cancelled. A cancelled request is not an error state.
  - A keyword is saved to recent searches when results are shown for it (or on Enter), not on every keystroke.
- **Rationale**: SC-003 allows at most 2 requests for a 6-letter keyword. FR-012 requires that older responses are discarded.
- **Alternatives considered**: a stream `debounceTime` via rxdart. That adds a dependency for one timer.

## R5. Recent searches storage

- **Decision**:
  - Add `shared_preferences`. `RecentSearchesStore` keeps a `List<String>` under `catalog.recent_searches`.
  - It holds at most 10 entries, newest first. Duplicates are removed case-insensitively, keeping the newest spelling. The keyword is trimmed and empty keywords are ignored.
  - It is cleared in `AuthController.signOut()` and `sessionEnded()`: a `signOutHooks` list that the controller calls, with the catalog store registered in it.
- **Rationale**: FR-015. The data isn't secret, so Constitution II (secure storage for tokens only; no secrets in prefs) is respected. `flutter_secure_storage` would be overkill and slower.
- **Alternatives considered**: an in-memory list, which fails "remembered after restart"; secure storage, which isn't needed.

## R6. Images, carousel and zoom

- **Decision**:
  - `cached_network_image` (already a dependency) with a brand placeholder (a navy-tint box with the bag icon) for both loading and error. `memCacheWidth` is set to the card's pixel width so decoded memory stays small.
  - The product page uses a `PageView` with a dot indicator. Tapping it opens `ImageViewer`, a full-screen `PageView` of `InteractiveViewer` (pinch, 1×–4×).
  - Relative media URLs are resolved against the API host. Absolute ones are used as they are.
- **Rationale**: FR-007 and FR-021 with no new packages. The disk cache satisfies SC-006.
- **Alternatives considered**: `photo_view` and `carousel_slider`. They are extra dependencies for behaviour the framework already offers.

## R7. Skeleton loaders

- **Decision**: `lib/core/widgets/skeleton.dart` provides `SkeletonBox` (a rounded box in `surfaceContainerHighest`) with a 1.2 s opacity pulse, which is disabled when `MediaQuery.disableAnimations` is set. The catalog builds `ProductCardSkeleton`, `ProductPageSkeleton` and `ShopTileSkeleton` from it.
- **Rationale**: FR-020 asks for placeholder shapes. They are cheap and look right in both themes.
- **Alternatives considered**: the `shimmer` package. It's a dependency and has the reduced-motion issue.

## R8. Money and date formatting

- **Decision**:
  - `formatTzs(Object amount)` in `lib/core/format/money.dart` accepts the API's decimal string or a num. It parses with `num.tryParse` and rounds half up to whole shillings. The output is `TZS ${NumberFormat('#,##0', 'en').format(v)}`. An invalid input gives `TZS —`.
  - `formatEat(DateTime utc)` in `lib/core/format/date.dart` adds a fixed +03:00 offset and formats as `d MMM yyyy` (for example `20 Sep 2026`).
- **Rationale**: Constitution VI. Tanzania (EAT) is UTC+3 all year with no daylight saving, so the `timezone` package isn't needed. The backend prices are `DecimalField` strings like `"12500.00"`.
- **Alternatives considered**: `NumberFormat.currency(name: 'TZS')`, which produces locale-dependent symbol placement and decimals.

## R9. Shop branding colours

- **Decision**:
  - `parseHexColor(String?)` accepts `#RRGGBB` or `RRGGBB`. Anything else returns null, and null falls back to brand navy `#0f2a4a` for the primary and teal `#2dd4bf` for the accent.
  - The header text and icon colour is white or black, whichever `ThemeData.estimateBrightnessForColor(primary)` says is readable.
  - The colours are applied only to the shop header and the accent chips, never to the whole app theme.
- **Rationale**: FR-017, which requires readable text. A shop's colours must not break dark mode or accessibility across the rest of the screen.
- **Alternatives considered**: theming the whole page with `ColorScheme.fromSeed(primary)`. It gives unpredictable contrast in dark mode.

## R10. Deep links

- **Decision**:
  - Android gets a second `intent-filter` on `MainActivity`: action `VIEW`, categories `DEFAULT` and `BROWSABLE`, scheme `https`, hosts `mangimall.com` and `www.mangimall.com`, path prefixes `/products/` and `/shops/`, with `autoVerify="false"` for this phase.
  - go_router receives the path through Flutter's default deep-link handling. The routes `/products/:id` and `/shops/:id` match the website.
  - An `:id` that isn't a number shows the "no longer available" state.
  - When a detail page is the root of the stack, Back calls `context.go(Routes.shopHome)`.
  - The redirect still runs, and a cold start goes through the splash. Rule 1 now redirects to `/splash?from=<original location>` when the original location isn't the splash. Once the auth state settles, the rules send the user to `from` if it is allowed for them (as a guest, or `_fits` when signed in), and to their default otherwise. This is the same `from` mechanism as R2.
  - Verified App Links (`/.well-known/assetlinks.json`) and iOS Associated Domains are **phase 008** release tasks, because they need the production domain and signing keys.
- **Rationale**: the clarification says to use the website addresses, and FR-018 must work from both a cold and a warm start.
- **Alternatives considered**: a custom `mangimall://` scheme, rejected in clarification; `app_links`, which isn't needed because go_router handles it.

## R11. Sharing

- **Decision**: add `share_plus`. Share sends `"<name> on MangiMall: ${Env.webBaseUrl}/products/<id>"`, and the same for shops. `Env.webBaseUrl` comes from `--dart-define=WEB_BASE_URL`, defaulting to `https://mangimall.com` in every environment.
- **Rationale**: FR-019. The website address works for recipients who don't have the app.
- **Alternatives considered**: a hand-written platform channel. That's needless work.

## R12. Media URLs in development

- **Decision**: there's no code workaround. The quickstart documents `adb reverse tcp:9000 tcp:9000` (or a LAN-reachable `AWS_S3_CUSTOM_DOMAIN`), as phase-001 V16 found. When an image can't be reached, it shows the placeholder (FR-021).
- **Rationale**: Constitution III says not to work around backend configuration in the client.
- **Alternatives considered**: rewriting `localhost` to `10.0.2.2` in the client. That's a dev-only hack that could leak into production.
