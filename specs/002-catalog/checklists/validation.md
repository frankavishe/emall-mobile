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
| C1 | Fresh install lands on Home (chips, grid, "Sign in") | Pass | 2026-12-15 | Pixel 10 Pro XL emulator, guest: Home with chips, grid, "Sign in". Fixed: the tall gap between the status bar and the Home app bar (double status-bar inset in `ShellScaffold`) is gone |
| C2 | First load: skeletons, then newest first, `TZS 12,500` prices | Partial | 2026-12-15 | Skeleton cards seen on a cold start; prices `TZS 10,000` format OK. EDGE throttle not run |
| C3 | Scroll to the end: no duplicates, end marker | Pass | 2026-12-15 | 27 products: page 1 then page 2 requested once each, end marker shown |
| C4 | Out-of-stock and "Only N left" badges | Partial | 2026-12-15 | "Only 5 left" shown with the server count. No out-of-stock product in seed data |
| C5 | New product, then pull to refresh: it appears first | Pending | | US1, emulator + web |
| C6 | Airplane mode: offline message, Retry loads after reconnect | Pending | | US1, emulator |
| C7 | Guest Orders → Sign in → back on Orders | Pending | | US1, emulator |
| C8 | Product images, zoom, rating, reviews | Partial | 2026-12-15 | 1-image product: page, viewer "1 / 1", Close OK. No 3-image or reviewed product in seed data; pinch not driven via adb. Re-run: 3-image "Sample USB-C Cable" shows the "1 / 3" pill, the viewer swipes to "2 / 3", and Close returns. Fixed: the "Cart is coming soon" SnackBar no longer carries over onto the viewer. No reviewed product in seed data |
| C9 | Product with no images and no reviews | Pending | | US2, emulator. Widget-tested: placeholder, "No reviews yet" |
| C10 | Unpublished product: "no longer available" | Pass | 2026-12-15 | Via link to a missing id (999999): "This product is no longer available" + Back to Home |
| C11 | Related row; Add to cart "coming soon" | Partial | 2026-12-15 | Add to cart SnackBar OK. Related row shows on "Sample USB-C Cable" (Electronics). No out-of-stock product in seed data |
| C12 | Search debounce: ≤ 2 requests for "cable" | Pass | 2026-12-15 | "cable" typed per key via adb: 2 requests (`ca`, `cable`), results match |
| C13 | No-match search state | Pass | 2026-12-15 | `No products match "zzqxw"` + hint |
| C14 | Category and price filters; min > max rejected | Pass | 2026-12-15 | min > max rejected, Apply disabled; Home & Kitchen + TZS 5,000–20,000 → correct query, chips, Clear all. No sub-categories in seed data. Fixed: the keyboard stays closed after Apply |
| C15 | Recent searches persist, remove, clear, sign-out | Partial | 2026-12-15 | Newest first, remove and restart persistence OK. Sign-out not run (no customer login). Fixed: typing "ca", pausing (its results load), then "ble" saves only "cable" |
| C16 | Categories tab tree and listings | Pending | | US4 |
| C17 | Shops list, search, branded and unbranded headers | Pending | | US5 |
| C18 | Unapproved or services-only shop | Pending | | US5 |
| C19 | Deep links, warm and cold; Share | Pending | | US6 |
| C20 | Regression: phase-001 V7 → "Browse without signing in" | Pending | | navigation rule 3.2 |
| C21 | No image re-downloads | Pending | | SC-006 |
| C22 | 1.3× text and dark mode | Pending | | FR-022 |
| C23 | Rider opens a product link and stays in the rider shell | Pending | | navigation rule 5 |
