# Implementation Plan: Product Catalog

**Branch**: `002-catalog` (spec directory; work currently on git branch `001-foundation-auth`) | **Date**: 2026-12-14 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/002-catalog/spec.md`

## Summary

This phase turns the customer shell's Home and Categories tabs into a real product catalog. It also lets people browse without signing in.

**Catalog**
- The Home tab: a grid of products with category chips. It loads 20 at a time with infinite scroll and pull-to-refresh.
- The Categories tab (a tree) and a product listing for each category.
- Search: products only, debounced, with recent searches kept on the device. Filters for category and price range.
- The product page: an image carousel with full-screen zoom, price in TZS, stock status, the shop, rating and read-only reviews, and related products. "Add to cart" is a placeholder.
- A shop list and a shop profile in the shop's own colours.
- The website's `/products/<id>` and `/shops/<id>` links open in the app, and pages can be shared.

**Cross-cutting changes**
- Guests get the same 5-tab customer shell. Cart, Orders and Account show a sign-in prompt, and after signing in the user returns to where they were.
- Catalog requests go through a new **public** HTTP client that has no auth interceptor, so an expired session can never break or end browsing.
- New shared helpers: TZS money formatting, East Africa Time date formatting and skeleton loaders.

No backend change is needed. Every endpoint already exists and is `AllowAny` (see [contracts/catalog-api.md](./contracts/catalog-api.md)).

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44.2 (stable)

**Primary Dependencies**:
- Existing: go_router, flutter_riverpod (+ riverpod_generator), dio, freezed/json_serializable, cached_network_image and intl.
- **New**: `shared_preferences` (recent searches) and `share_plus` (the share sheet).

**Storage**: `shared_preferences` holds only the list of recent search keywords, which isn't secret. `cached_network_image`'s disk cache holds images. Catalog data itself is not stored for offline use.

**Testing**: flutter_test, mocktail and http_mock_adapter for unit and widget tests (repository, pagination notifier, search debounce, formatters, redirect truth table and widgets). integration_test against the local dev backend (`integration_test/catalog_flow_test.dart`).

**Target Platform**: Android 6.0+ (minSdk 23, primary) and iOS 13+.

**Project Type**: Mobile app (client of the existing REST API in the separate `emall` repo).

**Performance Goals**:
- The first products appear in 2 s or less, and a product page in 1.5 s or less, on a mid-range phone over 4G (SC-001).
- Scrolling 200 products stays smooth at 60 fps (SC-002).
- At most 2 search requests per typed keyword (SC-003).

**Constraints**:
- No tokens are sent on catalog calls.
- 15 s timeouts with retry for idempotent GETs, as in phase 001.
- Media URLs must be reachable from the device (in dev: `adb reverse tcp:9000 tcp:9000`).
- The backend contract cannot change.

**Scale/Scope**: about 9 screens and widgets: Home, Categories, category listing, Search, filter sheet, product page, image viewer, shop list and shop profile. Plus a guest sign-in prompt for Cart, Orders and Account, a router change and 4 core helpers.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Assessment | Status |
|---|---|---|
| I. Server Is the Authority | The app shows only what the public endpoints return. Guest access to catalog routes is UX only, because the endpoints are `AllowAny` on the server. Riders and administrators keep their phase-001 destinations. Cart, Orders and Account still need a session from the server. | PASS |
| II. Secure Token & Data Handling | Catalog calls use a client **without** the Authorization header, so no token is exposed and no refresh happens there. Recent searches are not secret (they are not credentials, an MSISDN or payment data), so `shared_preferences` is allowed. They are cleared on sign-out. Dev logging still goes through `RedactingLogInterceptor`. | PASS |
| III. Contract Fidelity | Models mirror the real `CatalogProductListSerializer`, `CatalogProductDetailSerializer`, `CategoryTreeSerializer`, `CatalogShopListSerializer`, `CatalogShopProfileSerializer` and `ReviewDisplaySerializer`. Paths have no trailing slash. Pagination uses `?page=` and `page_size=20`. Where the code goes beyond `emall/specs/002-product-catalog`, this is recorded in contracts/catalog-api.md. | PASS |
| IV. Feature-First Clean Architecture | A new `lib/features/catalog/{data,domain,presentation}`. Data flows widget → notifier → `CatalogRepository` → `CatalogApi` → `publicApiClient`. Shared helpers go in `lib/core`. | PASS |
| V. Spec-Driven, Staged Delivery | Tasks are grouped by user story (US1 → US6), and each checkpoint is verified on the emulator against the local backend. | PASS |
| VI. Tanzania-First UX | Prices are shown as `TZS 12,500` (whole shillings) and dates in EAT (UTC+3). Every screen has skeleton, empty and offline/error-with-Retry states. Images are cached. The design follows the brand theme. | PASS |

**Post-design re-check (after Phase 1)**: PASS. The design adds no violations, and Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/002-catalog/
├── plan.md              # This file
├── research.md          # Phase 0 decisions (R1–R12)
├── data-model.md        # Client models, query validation, paged-list states
├── quickstart.md        # Run + validation guide (C1–C20)
├── contracts/
│   ├── catalog-api.md   # The 6 public endpoints as the app uses them
│   └── navigation.md    # Routes, guest rules, deep links (extends 001 navigation.md)
└── tasks.md             # Created by /speckit-tasks
```

### Source Code (repository root)

```text
lib/
├── app/
│   ├── env.dart                       # + WEB_BASE_URL (default https://mangimall.com)
│   ├── router.dart                    # guest rule 3, `from` return, catalog routes
│   └── shells/
│       └── sign_in_prompt.dart        # guest Cart/Orders/Account body
├── core/
│   ├── network/api_client.dart        # + publicApiClient (Retry → Connectivity → Log)
│   ├── format/
│   │   ├── money.dart                 # formatTzs(), parseTzs()
│   │   ├── date.dart                  # formatEat()
│   │   └── color.dart                 # parseHexColor(), readableOn()
│   └── widgets/skeleton.dart          # SkeletonBox, pulse animation
└── features/catalog/
    ├── data/
    │   ├── catalog_api.dart           # the 6 GETs, CancelToken support
    │   ├── catalog_repository.dart    # DTO → domain, 404 → NotFound
    │   ├── recent_searches_store.dart # shared_preferences, max 10
    │   └── dto/catalog_dtos.dart      # json_serializable DTOs
    ├── domain/
    │   ├── product_summary.dart  product_detail.dart  review.dart
    │   ├── category.dart  shop.dart  product_query.dart  paged.dart
    │   └── catalog_failures.dart     # CatalogNotFound
    └── presentation/
        ├── home_screen.dart  categories_screen.dart  category_products_screen.dart
        ├── search_screen.dart  filter_sheet.dart  search_controller.dart
        ├── product_screen.dart  image_viewer.dart
        ├── shop_list_screen.dart  shop_screen.dart
        ├── paged_products_notifier.dart  paged_shops_notifier.dart
        ├── categories_provider.dart  product_providers.dart  share_links.dart
        └── widgets/ (catalog_image, product_card, product_grid, product_card_skeleton,
                      product_page_skeleton, rating_stars, stock_badge, shop_header, related_row)

android/app/src/main/AndroidManifest.xml   # VIEW intent-filter for mangimall.com /products/ and /shops/
tool/seed_catalog.dart                     # dev-only: seeds test shops/products through the public, vendor and admin APIs (quickstart)

test/
├── core/ (money_test, date_test, color_test, skeleton_test, public_api_client_test)
├── features/catalog/ (catalog_repository_test, paged_products_notifier_test,
│                      search_controller_test, recent_searches_store_test,
│                      product_query_test, home_screen_test, product_screen_test,
│                      search_screen_test, shop_screen_test, shop_list_screen_test,
│                      paged_shops_notifier_test, product_card_test, product_grid_test,
│                      categories_screen_test, category_products_screen_test, share_links_test)
├── app/router_redirect_test.dart     # extended with the guest truth table
└── app/sign_in_prompt_test.dart
integration_test/
├── catalog_flow_test.dart             # guest browse → search → product → shop → sign-in return
└── auth_scenarios_test.dart           # V1/V8 expectations: guest lands on Home
```

**Structure Decision**: the same single Flutter project. Catalog code goes in one new feature folder, `catalog`, as Constitution IV requires. Shop pages live inside `catalog` rather than `vendor_status`, because they show the public view of a shop.

## Impact on Phase 001

- **Navigation rule 3 changes.** An unauthenticated user is no longer sent to Sign in from public routes. After the splash, a guest lands on `/shop/home`. The sign-out reasons `sessionEnded` and `passwordReset` still go to Sign in with their message, so phase-001 V7 is unchanged. See [contracts/navigation.md](./contracts/navigation.md).
- **Expectations to update:** phase-001 V1 (a fresh install now lands on Home) and V8 (after sign-out, the user lands on Home, and storage is still empty). In code: `integration_test/auth_scenarios_test.dart`, `auth_flow_test.dart`, `session_soak_test.dart`, `test/app/router_redirect_test.dart` and the `launchSignedOut` helper.
- **Account tab:** for a guest it shows the sign-in prompt instead of the profile.

## Complexity Tracking

No violations; nothing to justify.
