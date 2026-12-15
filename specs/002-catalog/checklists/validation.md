# 002 Catalog: validation record

Scenarios are from `quickstart.md` § Validation scenarios. Each is marked **Pass**, **Fail** or **Pending**, with the date and any notes.

Setup: dev backend on `0.0.0.0:8000`, MinIO reached through `adb reverse tcp:9000 tcp:9000`, data seeded with `dart run tool/seed_catalog.dart`, app started with `flutter run --dart-define=ENV=dev`.

## Automated gates

| Gate | Result | Date | Notes |
|---|---|---|---|
| `flutter analyze` | Pass | 2026-12-15 | No issues found (after US3) |
| `flutter test` | Pass | 2026-12-15 | 483 tests, including `product_screen_test`, `search_controller_test`, `search_screen_test` and `recent_searches_store_test` |

## Scenarios

| # | Scenario | Result | Date | Notes |
|---|---|---|---|---|
| C1 | Fresh install lands on Home (chips, grid, "Sign in") | Pending | | US1, emulator |
| C2 | First load: skeletons, then newest first, `TZS 12,500` prices | Pending | | US1, emulator (EDGE throttle) |
| C3 | Scroll to the end: no duplicates, end marker | Pending | | US1, emulator, ≥ 25 products |
| C4 | Out-of-stock and "Only N left" badges | Pending | | US1, emulator |
| C5 | New product, then pull to refresh: it appears first | Pending | | US1, emulator + web |
| C6 | Airplane mode: offline message, Retry loads after reconnect | Pending | | US1, emulator |
| C7 | Guest Orders → Sign in → back on Orders | Pending | | US1, emulator |
| C8 | Product images, zoom, rating, reviews | Pending | | US2, emulator. Widget-tested: carousel "1 / 3" + swipe, viewer, rating, reviews with EAT dates |
| C9 | Product with no images and no reviews | Pending | | US2, emulator. Widget-tested: placeholder, "No reviews yet" |
| C10 | Unpublished product: "no longer available" | Pending | | US2, emulator + web. Widget-tested: `CatalogNotFound` → Back to Home |
| C11 | Related row; Add to cart "coming soon" | Pending | | US2, emulator. Widget-tested: related row hidden on empty/error; Add to cart SnackBar and out-of-stock disabled |
| C12 | Search debounce: ≤ 2 requests for "cable" | Pending | | US3, emulator + backend log. Unit-tested: 5 keystrokes 100 ms apart → 1 request; superseded request cancelled |
| C13 | No-match search state | Pending | | US3, emulator. Widget-tested: `No products match "<kw>"` + hint |
| C14 | Category and price filters; min > max rejected | Pending | | US3, emulator. Widget-tested: chips, Clear all, min > max and negative rejected |
| C15 | Recent searches persist, remove, clear, sign-out | Pending | | US3, emulator. Unit-tested: store rules, restart, sign-out/session-end hooks |
| C16 | Categories tab tree and listings | Pending | | US4 |
| C17 | Shops list, search, branded and unbranded headers | Pending | | US5 |
| C18 | Unapproved or services-only shop | Pending | | US5 |
| C19 | Deep links, warm and cold; Share | Pending | | US6 |
| C20 | Regression: phase-001 V7 → "Browse without signing in" | Pending | | navigation rule 3.2 |
| C21 | No image re-downloads | Pending | | SC-006 |
| C22 | 1.3× text and dark mode | Pending | | FR-022 |
| C23 | Rider opens a product link and stays in the rider shell | Pending | | navigation rule 5 |
