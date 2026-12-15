# Tasks: Product Catalog

**Input**: Design documents from `/specs/002-catalog/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ (catalog-api.md, navigation.md), quickstart.md

**Tests**: INCLUDED. The constitution's Quality Gates require unit tests for networking and business logic (money formatting) and widget tests for key screens. Within each story, write the tests first and see them fail.

**Organization**: tasks are grouped by user story. Per Constitution V, each phase is one reviewable chunk and ends with a checkpoint that is verified on an emulator against the local backend, with seeded catalog data (quickstart Prerequisites).

## Format: `[ID] [P?] [Story] Description`
- **[P]**: can run in parallel (different files, no dependency on incomplete tasks).
- **[Story]**: US1–US6 from spec.md.
- **Paths**: relative to the mobile repo root (`C:\Users\User\Desktop\emall mobile`). Backend references are prefixed `emall/`. No backend changes in this phase.
- After any task that adds or changes `@freezed`, `@JsonSerializable` or `@riverpod` code, run `dart run build_runner build -d`.

---

## Phase 1: Setup

**Purpose**: dependencies, environment and platform configuration.

- [X] T001 Add `shared_preferences` and `share_plus` (latest stable) under `dependencies:` in `pubspec.yaml`, then run `flutter pub get`.
- [X] T002 [P] Create the folder skeleton `lib/features/catalog/{data/dto,domain,presentation/widgets}/`, `lib/core/format/`, `test/features/catalog/` and `tool/seed_images/` (each with a `.gitkeep` until real files land).
- [X] T003 [P] Write the dev seeding script `tool/seed_catalog.dart` (quickstart Prerequisites) using `package:dio` with **only** the existing APIs:
  - admin login (`X-Client: mobile`)
  - register 2 vendors (one GOODS shop with `primary_color`/`accent_color` set, one without)
  - approve the shops via the admin shop endpoint (see `emall/backend/apps/vendors/urls.py`)
  - as each vendor, `POST vendor/products` (multipart, images from `tool/seed_images/`) and `POST vendor/products/<id>/publish`
  It must give at least 25 products across at least 2 top-level categories with children (create the categories through `admin/categories` if they're missing), prices from TZS 1,000 to TZS 500,000, at least 1 out of stock, at least 1 low stock, at least 1 with no images and at least 1 with 3 images. It is idempotent (skip by name), prints the ids, and takes the flags `--api`, `--admin` and `--admin-password`. Add a few small JPEGs to `tool/seed_images/`. Run it before the first story checkpoint.
- [X] T004 [P] Add `static String get webBaseUrl` to `lib/app/env.dart`. It reads `String.fromEnvironment('WEB_BASE_URL')` and defaults to `https://mangimall.com` in every environment, with no trailing slash (research R11).
- [X] T005 [P] Add a second `<intent-filter android:autoVerify="false">` to `MainActivity` in `android/app/src/main/AndroidManifest.xml` with:
  - action `android.intent.action.VIEW`
  - categories `DEFAULT` and `BROWSABLE`
  - `<data android:scheme="https"/>`
  - hosts `mangimall.com` and `www.mangimall.com`
  - `android:pathPrefix` values `/products/` and `/shops/`

  Make sure `flutter_deeplinking_enabled` is not set to false (research R10). Leave iOS unchanged: Associated Domains are phase 008.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: core helpers, the public client, models, data layer, paged lists, shared widgets and the guest-aware router. **No user story can start until this phase is complete.**

### Core helpers
- [X] T006 [P] Write `test/core/money_test.dart` for `formatTzs`:
  - `"12500.00"` → `TZS 12,500`, `12500` → `TZS 12,500` and `"0.00"` → `TZS 0`
  - rounds half up: `"999.50"` → `TZS 1,000`, `"999.49"` → `TZS 999`
  - `"1234567.00"` → `TZS 1,234,567`
  - invalid or null → `TZS —`
- [X] T007 [P] Implement `formatTzs(Object? amount)` and `int? parseTzs(Object? amount)` in `lib/core/format/money.dart` (research R8). Use `num.tryParse`, round half up to whole shillings, and format with `NumberFormat('#,##0', 'en')`. T006 must pass.
- [X] T008 [P] Write `test/core/date_test.dart`: `formatEat(DateTime.utc(2026, 9, 20, 22, 30))` → `21 Sep 2026` (UTC+3 crosses midnight), and a local `DateTime` is converted to UTC first.
- [X] T009 [P] Implement `formatEat(DateTime t)` in `lib/core/format/date.dart` (research R8). Use `t.toUtc().add(const Duration(hours: 3))` and `DateFormat('d MMM yyyy', 'en')`, with no timezone package.
- [X] T010 [P] Write `test/core/color_test.dart`:
  - `parseHexColor('#0f2a4a')` and `('0F2A4A')` → `Color(0xFF0F2A4A)`
  - `''`, `null`, `'#12345'` and `'red'` → null
  - `readableOn(navy)` → white, `readableOn(Color(0xFFFFF59D))` → black
- [X] T011 [P] Implement `Color? parseHexColor(String?)` and `Color readableOn(Color bg)` in `lib/core/format/color.dart`, using `ThemeData.estimateBrightnessForColor` (research R9). T010 must pass.
- [X] T012 [P] Write `test/core/skeleton_test.dart`: `SkeletonBox` renders a rounded box in `colorScheme.surfaceContainerHighest`, animates (pulses), and is static when `MediaQuery(disableAnimations: true)`. It is excluded from semantics.
- [X] T013 [P] Implement `SkeletonBox({width, height, radius = 12})` in `lib/core/widgets/skeleton.dart`, with a 1.2 s opacity pulse between 0.4 and 1.0 (research R7). T012 must pass.

### Public client
- [X] T014 Write `test/core/public_api_client_test.dart`. Using `fake_adapter.dart` (`test/helpers/`):
  - A request made through `publicApiClient`, while `accessTokenHolderProvider` holds a token, has **no** `Authorization` header and does have `X-Client: mobile`.
  - A `401` is returned as an error, with **no** call to `auth/refresh` and no `sessionEnded`.
  - A connection error marks `isOfflineProvider` offline.
- [X] T015 Add `@Riverpod(keepAlive: true) Dio publicApiClient(Ref ref)` to `lib/core/network/api_client.dart`. It uses `Dio(apiBaseOptions())` with the interceptors `RetryInterceptor(dio: dio)`, `ConnectivityInterceptor(...)` (the same `isOfflineProvider` wiring as `apiClient`) and, in dev, `RedactingLogInterceptor()`, with **no AuthInterceptor** (research R1). T014 must pass.

### Domain models (data-model.md)
- [X] T016 [P] Create freezed models:
  - `lib/features/catalog/domain/category.dart`: `Category{slug, name, children: List<Category>}` and `CategoryRef{slug, name, parentSlug?}`.
  - `lib/features/catalog/domain/review.dart`: `Review{id, authorName, rating (1–5), comment?, createdAt (UTC)}`. "`comment` (an empty string maps to null)".
- [X] T017 [P] Create freezed models in `lib/features/catalog/domain/shop.dart`:
  - `enum BusinessType {goods, services}` ("unknown values map to goods")
  - `ShopRef{id, name, businessType, logoUrl?, primaryColor: Color?, accentColor: Color?}`
  - `ShopProfile` (ShopRef fields + `description`)
  - `ShopSummary` (ShopProfile fields + `productCount`, `serviceCount`)
  - a derived `initials`, from the first letters of the first two words
- [X] T018 [P] Create freezed models:
  - `lib/features/catalog/domain/product_summary.dart`: `ProductSummary{id, name, priceTzs:int, categorySlug?, inStock, stockQuantity, lowStock, shopName, shopLogoUrl?, thumbnailUrl?, averageRating: double?, reviewCount}`, with `StockBadge get stockBadge` = `outOfStock` when `!inStock`; `lowStock(stockQuantity)` when `lowStock`; otherwise `none`.
  - `lib/features/catalog/domain/product_detail.dart`: `ProductDetail{id, name, description, priceTzs, category: CategoryRef?, inStock, shop: ShopRef, images: List<ProductImage> (sorted by position), averageRating?, reviewCount, reviews}` and `ProductImage{id, url, position}`.
- [X] T019 [P] Write `test/features/catalog/product_query_test.dart`:
  - `ProductQuery.validate(min, max)` returns `PriceRangeError.negative` for a negative value and `PriceRangeError.minAboveMax` for min > max, and null when either is null or min ≤ max.
  - `toQueryParameters(page: 2)` includes only non-null values (`q` trimmed, empty → omitted; `category`; `min_price`; `max_price`; `shop`) plus `page: 2, page_size: 20`.
  - Two equal queries are `==` (a family key).
  - `isFiltered` is true only for category, min or max.
- [X] T020 Implement freezed `ProductQuery{q?, categorySlug?, minPrice?, maxPrice?, shopId?}` and `PriceRangeError` in `lib/features/catalog/domain/product_query.dart`. Rule: "Whole shillings, ≥ 0. If both are set, `minPrice ≤ maxPrice` (FR-014)." T019 must pass.
- [X] T021 [P] Create `lib/features/catalog/domain/paged.dart` (`Paged<T>{items, nextPage: int?, total, loadingMore = false, moreError: Object?}`, `hasMore => nextPage != null`) and `lib/features/catalog/domain/catalog_failures.dart` (`class CatalogNotFound extends ApiException` with status 404, reusing `lib/core/network/api_exception.dart`).

### Data layer (contracts/catalog-api.md)
- [X] T022 Create the json_serializable DTOs in `lib/features/catalog/data/dto/catalog_dtos.dart`. They mirror the wire JSON exactly:
  - `CategoryDto`, `ProductListItemDto`, `ProductDetailDto`, `ProductImageDto`, `ReviewDto`, `ShopDto` (+ `description?`, `product_count?`, `service_count?`), `CategoryRefDto`
  - `PageDto<T>{count, next, previous, results}`
  - `price` as a String. Nullable: `category`, `thumbnail_url`, `shop_logo_url`, `logo_url`, `average_rating`.

  Then run `build_runner`.
- [X] T023 Write `test/features/catalog/catalog_repository_test.dart` with http_mock_adapter. Use the JSON examples from contracts/catalog-api.md §1–6 as fixtures, and assert:
  - `price "9500.00"` → `priceTzs 9500`
  - `stock_status` → `inStock`
  - `primary_color ""` → null and `"#0f2a4a"` → a `Color`
  - `comment ""` → null
  - images sorted by `position`
  - `next: null` → `nextPage: null`, and a `next` URL → `page + 1`
  - `404` on product, related or shop detail → throws `CatalogNotFound`
  - `500` → `ApiException`
  - the request paths are `catalog/products` etc. with no trailing slash and no `Authorization` header
- [X] T024 Implement `CatalogApi` in `lib/features/catalog/data/catalog_api.dart` (a riverpod provider on `publicApiClientProvider`) with:
  - `categories()` → `GET catalog/categories?kind=PRODUCT`
  - `products(ProductQuery, {page, CancelToken?})`
  - `product(id)`, `related(id)`, `shops({q, page})`, `shop(id)`
- [X] T025 Implement `CatalogRepository` in `lib/features/catalog/data/catalog_repository.dart` (provider). It maps DTOs to domain types using `parseTzs` and `parseHexColor`, maps 404 → `CatalogNotFound` and other errors through `ApiException.from`, and never filters for visibility on the client (FR-002). T023 must pass.

### Paged lists (research R3)
- [X] T026 Write `test/features/catalog/paged_products_notifier_test.dart` with a mocktail `CatalogRepository`:
  - the first page loads
  - `loadMore()` appends page 2
  - a second `loadMore()` while one is in flight is ignored (one call)
  - items with ids already loaded are dropped
  - `nextPage == null` makes `loadMore` a no-op
  - an error while loading more sets `moreError` and keeps the items, and `retryMore()` recovers
  - `refresh()` replaces the items from page 1 and keeps the old data visible while loading
  - different `ProductQuery` keys have independent state
- [X] T027 Implement the codegen `@riverpod class PagedProducts` (family by `ProductQuery`) in `lib/features/catalog/presentation/paged_products_notifier.dart`, with `build`, `loadMore`, `retryMore` and `refresh`, and `page_size` 20. T026 must pass.
- [X] T028 [P] Implement `@Riverpod(keepAlive: true) Future<List<Category>> categories(Ref)` in `lib/features/catalog/presentation/categories_provider.dart`. It is used by the Home chips (US1), the filter sheet (US3) and the Categories tab (US4).

### Shared widgets
- [X] T029 [P] Write `test/features/catalog/product_card_test.dart`:
  - The card shows the name (max 2 lines, ellipsis), `TZS 12,500`, the shop name, and the rating with the count only when `reviewCount > 0`.
  - Badges: "Out of stock" when not in stock, "Only 3 left" for `lowStock(3)`, and no badge otherwise.
  - With a null `thumbnailUrl` it shows the brand placeholder.
  - It has a single semantics label like "USB-C Cable, TZS 9,500, Kofi's Electronics".
  - Tapping it calls `onTap`.
- [X] T030 [P] Implement the widgets in `lib/features/catalog/presentation/widgets/`:
  - `catalog_image.dart`: `CachedNetworkImage` with a brand placeholder for loading and errors (a navy-tint box with `Icons.shopping_bag_outlined`) and `memCacheWidth` from the layout width × devicePixelRatio (research R6)
  - `stock_badge.dart`
  - `rating_stars.dart`: shows the rating to 1 decimal place, labelled "Rated 4.5 out of 5"
- [X] T031 Implement `product_card.dart` and `product_card_skeleton.dart` (built from `SkeletonBox`) in `lib/features/catalog/presentation/widgets/`. T029 must pass.
- [X] T032 Write `test/features/catalog/product_grid_test.dart` with an overridden `pagedProductsProvider`:
  - it shows 6 skeleton cards while loading
  - scrolling within 600 px of the end calls `loadMore`
  - the end marker ("You've seen everything") appears when `!hasMore`
  - a "Couldn't load more · Retry" row appears on `moreError`
  - pull-to-refresh calls `refresh`
  - with empty items it shows the `empty` widget
  - a first-page error shows the `ApiException` message with Retry, and the offline message when offline
- [X] T033 Implement `ProductGrid({required ProductQuery query, Widget? header, Widget? empty})` in `lib/features/catalog/presentation/widgets/product_grid.dart`. It's a `RefreshIndicator` around a `CustomScrollView` with a 2-column `SliverGrid` (3 columns when the width is at least 600), the optional header sliver, the skeleton, empty and error states, and the load-more footer. Tapping a card does `context.push('/products/<id>')`. T032 must pass.

### Guest-aware router (contracts/navigation.md)
- [X] T034 Extend `test/app/router_redirect_test.dart` with the full **truth table** from contracts/navigation.md. Every path class × {guest none/signedOut, guest sessionEnded/passwordReset, customer, vendor-shopper, vendor-seller, rider}, plus:
  - rule 1 `/splash?from=`
  - rule 4 `from` that fits or doesn't fit
  - the `from` sanitiser rejects `//evil.com`, `https://x` and unknown paths
  - the existing phase-001 cases updated for guest landing: an unauthenticated user on `/shop/home` now stays
- [X] T035 Implement the navigation changes in `lib/app/router.dart`:
  - `Routes.search`, `Routes.shops`, `productPath(id)`, `shopPath(id)`, `categoryPath(slug)`
  - `Routes.publicCatalog` and a `_isPublicCatalog(path)` matcher
  - `safeFrom(String?)`
  - rule 1 `from`, rule 3 (3.1–3.5), rule 4 `from` and the rule 5 catalog fit in `_fits`

  `authRedirect` stays pure. T034 must pass.
- [X] T036 Add `void continueAsGuest()` to `AuthController` in `lib/features/auth/presentation/auth_controller.dart`. It sets `AuthState.unauthenticated()` (reason `none`), like `backToSignIn`. Add a "Browse without signing in" `TextButton` to `lib/features/auth/presentation/sign_in_screen.dart`, which calls it and then `context.go(Routes.shopHome)`. Make sign-in carry the `from` query parameter: the router reads it in rule 4. Extend `test/features/auth/sign_in_screen_test.dart` and `auth_controller_test.dart`.
- [X] T037 [P] Write `test/app/sign_in_prompt_test.dart`:
  - `SignInPrompt` for orders shows "Sign in to see your orders"
  - "Sign in" calls `context.push('/sign-in?from=/shop/orders')`
  - "Create account" pushes `/register`
  - The router's guest Cart, Orders and Account tabs render `SignInPrompt`; for a signed-in user they render the placeholder or `AccountScreen`
- [X] T038 Implement `SignInPrompt({required IconData icon, required String title, required String message, required String fromPath})` in `lib/app/shells/sign_in_prompt.dart`, using `PrimaryButton` from `lib/core/widgets/`. T037's widget part must pass.
- [X] T039 Wire the guest-aware tabs in `lib/app/router.dart`: `/shop/cart` and `/shop/orders` → `SignInPrompt` for a guest and the existing `PlaceholderTab` when signed in; `/shop/account` → `SignInPrompt` for a guest and `AccountScreen` when signed in. Read the auth state through a small `GuestAware` builder widget. Make sure `VerifyEmailBanner` is never shown to guests (`lib/app/shells/shell_scaffold.dart`). T037 must fully pass. This gives a guest a way to reach Sign in (Account tab) before US1, which T040 relies on.
- [X] T040 Update the phase-001 tests and helpers for the guest landing:
  - `integration_test/helpers.dart`: `launchSignedOut` now waits for Home and then opens Sign in through the Account tab's `SignInPrompt`; `signOut` expects Home.
  - `integration_test/auth_scenarios_test.dart` (V1/V8 expectations: Home as a guest)
  - `integration_test/auth_flow_test.dart`
  - `integration_test/session_soak_test.dart`
  - `test/app/app_boot_test.dart`

  `flutter test` must be green.

**Checkpoint**: `flutter analyze` is clean and `flutter test` is green. On the emulator, a fresh install lands on Home (still the placeholder), the guest Account tab offers Sign in, and C20 (phase-001 V7: session ended → Sign in with message → "Browse without signing in" → Home) passes.

---

## Phase 3: User Story 1 - Browse products on the Home tab (Priority: P1) 🎯 MVP

**Goal**: guests and signed-in shoppers see category chips and an infinitely scrolling product grid on Home. Guest Cart, Orders and Account tabs prompt sign-in and return afterwards.

**Independent Test**: as a guest and as a customer against seeded data, scroll Home to the end with no duplicates, check prices and badges, pull to refresh, go offline and Retry, then Orders → Sign in → back on Orders (quickstart C1–C7).

### Tests for User Story 1
- [X] T041 [P] [US1] Write `test/features/catalog/home_screen_test.dart`:
  - the AppBar has a search field (tapping it pushes `/search`) and a "Shops" action with a tooltip
  - a guest sees a "Sign in" text button and a customer does not
  - category chips come from `categoriesProvider` (top-level only)
  - the grid renders the products, the empty state ("No products yet. Check back soon."), the offline state, and a card badge "Only 3 left"

### Implementation for User Story 1
- [X] T042 [US1] Implement `HomeScreen` in `lib/features/catalog/presentation/home_screen.dart`:
  - a `SliverAppBar` with the brand logo, a read-only search field (→ `/search`), a Shops `IconButton` (→ `/shops`, tooltip "Shops") and the guest "Sign in" button (→ `/sign-in?from=/shop/home`)
  - a header with a horizontal `ChoiceChip` row of top-level categories (→ `categoryPath(slug)`, registered in T044 with `CategoryProductsScreen` from T043)
  - `ProductGrid(query: const ProductQuery())`

  T041 must pass.
- [X] T043 [US1] Write `test/features/catalog/category_products_screen_test.dart` (titled with the category name; uses `ProductQuery(categorySlug: slug)`; empty state "No products in this category yet."), then implement `CategoryProductsScreen({slug, name})` in `lib/features/catalog/presentation/category_products_screen.dart`: an AppBar with the title, and `ProductGrid(query: ProductQuery(categorySlug: slug), empty: "No products in this category yet.")`. The search action is added in T061, once `/search` exists.
- [X] T044 [US1] Wire Home and category listings in `lib/app/router.dart`: `/shop/home` → `HomeScreen`, and the top-level route `/categories/:slug` (`?name=`) → `CategoryProductsScreen` (T043), so the Home chips open real listings from US1 on. T041 must pass. *(Done: also added temporary `PlaceholderTab` stubs for `/search` and `/shops` so Home's search field and Shops action don't hit go_router's error page; T061 and T073 replace them.)*
- [ ] T045 [US1] Emulator checkpoint: run quickstart C1–C7 with seeded data and `adb reverse tcp:9000 tcp:9000`, and record the results in `specs/002-catalog/checklists/validation.md` (create it from the quickstart table).

**Checkpoint**: US1 works end to end; this is the MVP slice (with US2).

---

## Phase 4: User Story 2 - View a product (Priority: P1)

**Goal**: the product page has a carousel and full-screen zoom, price, stock, category, description, the shop row, rating and reviews, related products, and the "Add to cart" placeholder.

**Independent Test**: open products with 3 images plus reviews and with none, and an unpublished one. Check the related row and the coming-soon Add to cart (C8–C11).

### Tests for User Story 2
- [X] T046 [P] [US2] Write `test/features/catalog/product_screen_test.dart` with overridden providers:
  - a skeleton while loading
  - a 3-image carousel with an indicator "1 / 3", and swiping updates it
  - 0 images → the brand placeholder
  - "4.5" with "(2 reviews)", and each review shows the name, stars, comment and `formatEat` date
  - 0 reviews → "No reviews yet" and no stars
  - `CatalogNotFound` → "This product is no longer available" with a "Back to Home" button
  - the related row is hidden when the list is empty or loading fails
  - "Add to cart" shows a SnackBar "Cart is coming soon", and is disabled with "Out of stock" when not in stock
  - the shop row shows the logo or initials and the name, and pushes `/shops/<id>`

### Implementation for User Story 2
- [X] T047 [US2] Implement the `productDetailProvider(int id)` and `relatedProductsProvider(int id)` (autoDispose families via `CatalogRepository`) in `lib/features/catalog/presentation/product_providers.dart`.
- [X] T048 [P] [US2] Implement the following in `lib/features/catalog/presentation/widgets/`:
  - `related_row.dart`: a horizontal list of `ProductCard`s with a fixed width of 160, hidden on empty or error
  - `product_page_skeleton.dart`
- [X] T049 [P] [US2] Implement `ImageViewer({required List<ProductImage> images, int initialIndex})` in `lib/features/catalog/presentation/image_viewer.dart`: a black full-screen `PageView` of `InteractiveViewer` (`minScale 1`, `maxScale 4`) with a close button (tooltip "Close") and an "n / N" counter (research R6).
- [X] T050 [US2] Implement `ProductScreen(id)` in `lib/features/catalog/presentation/product_screen.dart`:
  - a `PageView` carousel of `CatalogImage` with an indicator; tapping opens `/products/:id/images?i=`
  - name, `formatTzs` price, stock text, category name, description
  - a shop `ListTile` → `/shops/<id>`
  - a rating summary and the reviews list
  - `RelatedRow`
  - a bottom "Add to cart" `FilledButton` (coming-soon SnackBar; disabled when out of stock) (FR-010)
  - `CatalogNotFound` → the no-longer-available state (FR-011)

  T046 must pass.
- [X] T051 [US2] Add the routes `/products/:id` → `ProductScreen` and `/products/:id/images` → `ImageViewer` (top level, outside the shells) in `lib/app/router.dart`. A non-numeric `:id` shows the not-found state directly, without sending a request. When `!context.canPop()`, the AppBar back button and `PopScope` go to `Routes.shopHome` (navigation.md "Back from a root detail page"). *(Done: the root-back behaviour lives in `widgets/root_back.dart` for reuse by the shop page in T073; `/products/:id/images` reads `productDetailProvider`, so a deep link to it works too; the carousel is capped at half the screen height.)*
- [ ] T052 [US2] Emulator checkpoint: quickstart C8–C11. Record them in `checklists/validation.md`.

**Checkpoint**: US1 + US2 = browse and view, the MVP.

---

## Phase 5: User Story 3 - Search and filter (Priority: P2)

**Goal**: debounced product search with category and price filters, active-filter chips, and recent searches on the device.

**Independent Test**: search "cable", apply a category and a price range, clear the filters, and restart the app to see the recent searches; sign out to clear them (C12–C15).

### Tests for User Story 3
- [X] T053 [P] [US3] Write `test/features/catalog/recent_searches_store_test.dart` using `SharedPreferences.setMockInitialValues`. The rules: "trim, and ignore empty keywords; remove an existing case-insensitive match, then insert at index 0; keep at most 10; `remove(keyword)` removes one, and `clear()` removes all". The key is `catalog.recent_searches`.
- [X] T054 [P] [US3] Write `test/features/catalog/search_controller_test.dart` with `fakeAsync` and a mock repository:
  - typing "c", "ca", "cab", "cabl", "cable" at 100 ms intervals sends **one** query, after 400 ms
  - a new keyword cancels the previous `CancelToken`
  - a late response for an old keyword never replaces the current results
  - setting the filters re-queries immediately (no debounce)
  - `clearFilters()` keeps the keyword
  - a keyword is saved to recent searches only when its results arrive or on submit
- [X] T055 [P] [US3] Write `test/features/catalog/search_screen_test.dart`:
  - with an empty box, the recent list shows (newest first, each with a remove button labelled "Remove <kw>", and "Clear")
  - with no results: `No products match "<kw>"` plus the hint "Check the spelling or clear filters"
  - the filter sheet shows the category tree and min/max fields; min > max shows "Minimum price can't be more than the maximum" and Apply stays disabled
  - a negative value shows "Prices can't be negative"
  - the active filters show as `InputChip`s with delete, plus "Clear all"
  - opened with `?category=phones`, the screen starts with that chip

### Implementation for User Story 3
- [X] T056 [US3] Implement `RecentSearchesStore` in `lib/features/catalog/data/recent_searches_store.dart` (a provider over `SharedPreferences`) with `list()`, `add(kw)`, `remove(kw)` and `clear()`. T053 must pass.
- [X] T057 [US3] Add sign-out hooks:
  - a `List<Future<void> Function()> signOutHooks` provider in `lib/features/auth/presentation/auth_controller.dart`
  - `signOut()` and `sessionEnded()` await them (errors ignored)
  - register `RecentSearchesStore.clear` in `lib/features/catalog/data/recent_searches_store.dart`

  Extend `test/features/auth/auth_controller_test.dart` to check the hooks run on both paths (FR-015). *(Done: `recentSearchesStoreProvider` registers its hook when built; `App.initState` reads it so it is registered from launch.)*
- [X] T058 [US3] Implement the codegen `SearchController` in `lib/features/catalog/presentation/search_controller.dart`. Its state is `{text, query: ProductQuery?}`, with a 400 ms debounce `Timer`, cancellation of the superseded request through a `CancelToken` passed via the repository, filter setters and `clearFilters()`. Results come from `pagedProductsProvider(query)`. T054 must pass. *(Done as `ProductSearch` (`productSearchProvider(initialCategory)`), since Flutter already exports a `SearchController`. Cancellation lives in `PagedProducts.build`: each query's autoDispose entry owns a `CancelToken` that is cancelled when the search moves on. Added `fake_async` as a dev dependency. Emulator fix: a keyword is remembered on submit, or once its results have stayed on screen for `ProductSearch.settle` (2 s), so a pause mid-word isn't saved.)*
- [X] T059 [P] [US3] Implement `FilterSheet` in `lib/features/catalog/presentation/filter_sheet.dart`, a modal bottom sheet with:
  - a category picker (an "All categories" radio plus an expandable tree from `categoriesProvider`)
  - min and max `TextField`s (digits only, prefixed `TZS`)
  - validation from `ProductQuery.validate` with the messages in T055
  - "Reset" and "Apply"
- [X] T060 [US3] Implement `SearchScreen({String? initialCategory})` in `lib/features/catalog/presentation/search_screen.dart`:
  - an autofocused `TextField` in the AppBar with clear (tooltip "Clear search") and a filter `IconButton` (tooltip "Filters", with a badge when filtered)
  - with an empty box, the recent searches list
  - otherwise the active-filter chips + "Clear all" and a `ProductGrid(query)` with the no-match empty state

  T055 must pass.
- [X] T061 [US3] Add the route `/search` (`?category=`) → `SearchScreen` in `lib/app/router.dart`, point Home's search field at it, and add a search `IconButton` (tooltip "Search in this category") to `CategoryProductsScreen` that pushes `/search?category=<slug>`. Extend `category_products_screen_test.dart` for it.
- [ ] T062 [US3] Emulator checkpoint: quickstart C12–C15. For C12, count the `GET /api/catalog/products?q=` lines in the backend log. Record the results.

**Checkpoint**: US3 works independently on top of Phase 2 and US1's Home.

---

## Phase 6: User Story 4 - Browse by category (Priority: P2)

**Goal**: the Categories tab has an alphabetical expandable tree and per-category listings; a parent listing includes its children.

**Independent Test**: expand a parent, open the parent and child listings, and search from a listing (C16).

### Tests for User Story 4
- [ ] T063 [P] [US4] Write `test/features/catalog/categories_screen_test.dart`:
  - the tree is alphabetical, and a parent has an "All <Parent>" entry followed by its children
  - tapping one pushes `/categories/<slug>?name=<Name>`
  - loading, error and Retry states

### Implementation for User Story 4
- [ ] T064 [US4] Implement `CategoriesScreen` in `lib/features/catalog/presentation/categories_screen.dart` (`ExpansionTile` per parent; skeleton rows while loading; `AsyncView` error with Retry).
- [ ] T065 [US4] Wire `/shop/categories` → `CategoriesScreen` in `lib/app/router.dart` (the `/categories/:slug` listing route already exists from T044). T063 must pass.
- [ ] T066 [US4] Emulator checkpoint: quickstart C16. Record the result.

---

## Phase 7: User Story 5 - Discover shops (Priority: P3)

**Goal**: a searchable alphabetical shop list and branded shop profiles listing that shop's products.

**Independent Test**: list, search, and open a branded and an unbranded shop, then a no-longer-approved shop and a services-only shop (C17–C18).

### Tests for User Story 5
- [ ] T067 [P] [US5] Write `test/features/catalog/paged_shops_notifier_test.dart`, covering the same behaviours as T026 for shops keyed by the search string. Write `test/features/catalog/shop_list_screen_test.dart`:
  - tiles show the logo, or the initials when the logo is null or fails
  - the name, a 2-line description excerpt and "12 products"
  - search is debounced (400 ms) and re-queries
  - empty ("No shops found") and error states
- [ ] T068 [P] [US5] Write `test/features/catalog/shop_screen_test.dart`:
  - the header uses `primaryColor` when set, with `readableOn` text
  - null colours fall back to brand navy and teal
  - the description shows
  - the grid uses `ProductQuery(shopId: id)`
  - `productCount` 0 or an empty result → "This shop has no products yet."
  - `CatalogNotFound` → "This shop is no longer available"

### Implementation for User Story 5
- [ ] T069 [US5] Implement the codegen `PagedShops` (family by `String q`) in `lib/features/catalog/presentation/paged_shops_notifier.dart`, plus `shopProfileProvider(int id)` in `product_providers.dart` (rename the file to `catalog_providers.dart` if that's clearer, and update the imports). The T067 notifier tests must pass.
- [ ] T070 [P] [US5] Implement `ShopHeader(profile)` in `lib/features/catalog/presentation/widgets/shop_header.dart`: the brand-coloured background (research R9), the logo in a circle (or initials) and the name. The colours are applied only to the header.
- [ ] T071 [US5] Implement `ShopScreen(id)` in `lib/features/catalog/presentation/shop_screen.dart` (`ShopHeader` as the grid header, then `ProductGrid(query: ProductQuery(shopId: id))`, with the not-found state). T068 must pass.
- [ ] T072 [US5] Implement `ShopListScreen` in `lib/features/catalog/presentation/shop_list_screen.dart`: a search field and a paged `ListView` with `ShopTileSkeleton`, loading more within 600 px of the end. T067's screen tests must pass.
- [ ] T073 [US5] Add the routes `/shops` → `ShopListScreen` and `/shops/:id` → `ShopScreen` (top level; a non-numeric id → the not-found state without a request; the root-back rule from T051) in `lib/app/router.dart`. Check that Home's Shops action and the product page's shop row navigate correctly.
- [ ] T074 [US5] Emulator checkpoint: quickstart C17–C18. Record the results.

---

## Phase 8: User Story 6 - Open shared product and shop links (Priority: P3)

**Goal**: website links open the right page from a running or a closed app, and pages can be shared.

**Independent Test**: use `adb shell am start -a android.intent.action.VIEW -d https://mangimall.com/products/<id>` (and `/shops/<id>`, and a deleted id) with the app running and with it force-stopped, then share a product (C19, C23).

### Tests for User Story 6
- [ ] T075 [P] [US6] Add deep-link cases to `test/app/router_redirect_test.dart`:
  - `AuthUnknown` at `/products/7` → `/splash?from=%2Fproducts%2F7`
  - then a guest → `/products/7`, and a customer → `/products/7`
  - a rider → `/rider/home`
  - a vendor in seller mode → `/seller/home`
  - sessionEnded → `/sign-in?reason=sessionEnded`
- [ ] T076 [P] [US6] Write `test/features/catalog/share_links_test.dart`:
  - `productShareText(id: 7, name: 'USB-C Cable')` → `USB-C Cable on MangiMall: https://mangimall.com/products/7`
  - `shopShareText` → `…/shops/5`
  - both use `Env.webBaseUrl`

### Implementation for User Story 6
- [ ] T077 [US6] Implement `productShareText` and `shopShareText` in `lib/features/catalog/presentation/share_links.dart`. Add a Share `IconButton` (tooltip "Share") to the `ProductScreen` and `ShopScreen` AppBars that calls `SharePlus.instance.share(ShareParams(text: …))` (research R11). T076 must pass.
- [ ] T078 [US6] Check the splash `from` hand-off end to end in `lib/app/router.dart` and `lib/features/auth/presentation/splash_screen.dart`: after the session is restored (or found missing), the router lands on `from`. T075 must pass.
- [ ] T079 [US6] Emulator checkpoint: quickstart C19 (warm and cold; product, shop and deleted id; share sheet content) and C23 (rider + product link). Also check that a vendor in Seller mode who opens a link lands on Seller home (spec edge case). Record the results.

---

## Phase 9: Polish & Cross-Cutting Concerns

- [ ] T080 [P] Run an accessibility and dark-mode pass across `lib/features/catalog/presentation/` and `lib/app/shells/sign_in_prompt.dart`: tap targets ≥ 48dp, `tooltip`/`Semantics` on icon-only buttons, card semantics merged, no overflow at 1.3× text. Extend `test/app/accessibility_test.dart` to Home, product, search and shop screens in light and dark (FR-022, C22).
- [ ] T081 Write `integration_test/catalog_flow_test.dart` against the seeded dev backend: a fresh guest lands on Home → scroll until a second page loads → open a product → open its shop → back → search "a" with a category filter → open Orders → Sign in (customer) → lands on Orders. Also add a guest Sign out → Home case.
- [ ] T082 [P] Log-audit spot check: confirm that `RedactingLogInterceptor` output for catalog calls has no `Authorization` header (the public client never sends one) and that recent searches are not logged. Record the result in `checklists/validation.md`.
- [ ] T083 [P] Update `README.md`: the catalog features, `--dart-define=WEB_BASE_URL`, `adb reverse tcp:9000 tcp:9000`, the seed script command, and the deep-link test command.
- [ ] T084 Run the full quickstart C1–C23 (including C21 image re-download and C22 accessibility) plus `flutter analyze`, `flutter test` and the integration tests (`catalog_flow_test`, `auth_scenarios_test`, `auth_flow_test`). Record everything in `specs/002-catalog/checklists/validation.md`, including SC-001 and SC-002 on a physical device if one is available. Otherwise list both as **Open follow-ups** under "Follow-ups" in `validation.md`, next to phase 001's SC-001 (the attached phone shows "unauthorized" in adb).
- [ ] T085 Commit on the feature branch with the attribution trailer. Ask before pushing.

---

## Dependencies & Execution Order

### Phase Dependencies
- **Setup (Phase 1)** has no dependencies.
- **Foundational (Phase 2)** depends on Setup and **blocks all stories**. Its order: helpers (T006–T013) and the public client (T014–T015) → models (T016–T021) → data (T022–T025) → paged lists (T026–T028) → widgets (T029–T033). The router and guest-tab work (T034–T040) can go in parallel with models and data; T040 needs T037–T039.
- **US1 (Phase 3)** depends on Phase 2. It's the MVP entry point.
- **US2 (Phase 4)** depends on Phase 2. It is independent of US1, except that cards on Home are how you reach it manually; testing it alone via `/products/<id>` works.
- **US3 (Phase 5)** depends on Phase 2. Its search entry point is on Home (US1, T061 links it), but the screen is testable alone.
- **US4 (Phase 6)** depends on Phase 2 and on the category listing route from US1 (T043–T044); US4 adds the Categories tab.
- **US5 (Phase 7)** depends on Phase 2. The product page's shop row (US2) and the Home Shops action (US1) link into it.
- **US6 (Phase 8)** depends on the US2 and US5 routes (`/products/:id`, `/shops/:id`).
- **Polish (Phase 9)** depends on all the stories.

### Within Each Story
Tests (written first, and failing) → providers/state → widgets → screens → router wiring → checkpoint on the emulator.

### Parallel Opportunities
- **Setup**: T002–T005 together.
- **Phase 2**: T006/T008/T010/T012 (tests) and T007/T009/T011/T013 are all different files. T016, T017, T018, T019 and T021 run together, as do T028, T029 and T030. The router (T034–T040) can go alongside T016–T033.
- **Stories**: after Phase 2, US1, US2, US3 and US4 can proceed in parallel (different screens); US5 after US2's shop row exists, or in parallel with a stubbed link.
- **Within stories**: all the test tasks marked [P].

## Parallel Example: Phase 2
```text
Task: "T006 money_test.dart"        + "T007 money.dart"
Task: "T010 color_test.dart"        + "T011 color.dart"
Task: "T016 category/review models" + "T017 shop models" + "T018 product models"
Task: "T034 router truth table"     (router track, independent of the models)
```

## Parallel Example: User Story 3
```text
Task: "T053 recent_searches_store_test.dart"
Task: "T054 search_controller_test.dart"
Task: "T055 search_screen_test.dart"
Task: "T059 filter_sheet.dart"
```

## Implementation Strategy

### MVP First (US1 + US2)
1. Phase 1, Setup.
2. Phase 2, Foundational (including the guest router). Stop and review: the redirect truth table is green and V7 is still correct (C20).
3. Phase 3, US1. Stop and review on the emulator (C1–C7).
4. Phase 4, US2. Stop and review (C8–C11). **The MVP is guests and customers browsing and viewing products.**

### Incremental Delivery
5. US3, then US4. Each is a reviewed chunk.
6. US5, then US6.
7. Polish, full quickstart, commit.

Each phase is one reviewable chunk (Constitution V). Do not start the next phase until the current checkpoint has passed on a running emulator against the local backend.

## Requirement Traceability (summary)
| Requirements | Tasks |
|---|---|
| FR-001 (guest access) | T014, T015, T034–T040, T044 |
| FR-002 (server visibility) | T025 |
| FR-003 (Home grid) | T027, T033, T042 |
| FR-004 (card content, TZS, badges) | T006, T007, T018, T029–T031 |
| FR-005 (pull to refresh) | T027, T032, T033 |
| FR-006 (category tree and listings) | T028, T043, T044, T063–T065 |
| FR-007 (carousel, zoom, details) | T046, T049, T050 |
| FR-008 (rating and reviews, EAT dates) | T008, T009, T046, T050 |
| FR-009 (related) | T047, T048 |
| FR-010 (Add to cart placeholder) | T046, T050 |
| FR-011 (no longer available) | T021, T023, T025, T050, T071 |
| FR-012 (debounced products-only search) | T054, T058, T060 |
| FR-013 (filters and chips) | T055, T059, T060 |
| FR-014 (invalid price range) | T019, T020, T059 |
| FR-015 (recent searches) | T053, T056, T057 |
| FR-016 (shop list) | T067, T069, T072 |
| FR-017 (shop profile, colours) | T010, T011, T068, T070, T071 |
| FR-018 (deep links) | T005, T035, T051, T073, T075, T078 |
| FR-019 (share) | T004, T076, T077 |
| FR-020 (loading, empty and error states) | T012, T013, T032, T033 |
| FR-021 (image cache) | T030, T084 (C21) |
| FR-022 (accessibility) | T080 |
