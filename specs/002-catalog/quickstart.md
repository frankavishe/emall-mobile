# Quickstart & Validation: Product Catalog

## Prerequisites
- Everything from `specs/001-foundation-auth/quickstart.md` §1–2: the backend on `0.0.0.0:8000` with Postgres and MinIO, and the emulator.
- **Media reachable from the emulator.** Run `adb reverse tcp:9000 tcp:9000`, or set a LAN-reachable `AWS_S3_CUSTOM_DOMAIN` (research R12). Without it, every image shows the placeholder.
- **Catalog test data.** You need at least 25 published products across at least 2 approved shops:
  - at least 1 shop with brand colours and a logo, and 1 without
  - at least 2 top-level categories with sub-categories
  - prices from TZS 1,000 to TZS 500,000
  - at least 1 product out of stock and 1 with low stock
  - at least 1 product with 0 images and 1 with 3 or more
  - at least 1 product with reviews (made through the web app after a delivered order)

  Create it with the dev seeding script, which uses **only the public, vendor and admin APIs** (no backend change):
  ```
  dart run tool/seed_catalog.dart --api http://localhost:8000/api/ --admin <email> --admin-password <pw>
  ```
  It registers 2 vendors, approves their shops through the admin API, creates and publishes products (with images from `tool/seed_images/`), and prints the ids used below. It's safe to re-run, because existing items are skipped by name.

  The backend's `seed_sample_product` and `seed_admin` commands can provide one extra shop and an admin account.

## Run
```
flutter pub get
dart run build_runner build -d
flutter run --dart-define=ENV=dev
```

## Automated checks
```
flutter analyze                                        # No issues found
flutter test                                           # unit + widget, includes the redirect truth table
flutter test integration_test/catalog_flow_test.dart   # emulator + local backend + seeded data
flutter test integration_test/auth_scenarios_test.dart # phase-001 scenarios with the updated guest expectations
```

## Validation scenarios
Mark each one Pass, Fail or Pending in `checklists/validation.md`.

| # | Steps | Expected | Covers |
|---|---|---|---|
| C1 | Fresh install, launch with no session | Splash, then **Home** with category chips, a product grid and a "Sign in" entry. Not the Sign in screen. | FR-001, US1 |
| C2 | Home on first load (throttle the network with the emulator's "Cellular: EDGE") | Skeleton cards, then products newest first. Prices like `TZS 12,500`. | US1-1, FR-004, FR-020 |
| C3 | Scroll Home to the end (≥ 25 products) | The next pages append and the scroll position stays put. Every product appears exactly once, then the end marker. | US1-2/3, SC-002 |
| C4 | Out-of-stock and low-stock products | "Out of stock" badge; "Only N left" with the server's count | US1-4, FR-004 |
| C5 | Publish a new product on the web, then pull to refresh on Home | The new product appears first | FR-005 |
| C6 | Airplane mode, then open Home or pull to refresh | Offline message with Retry; Retry after reconnecting loads | US1-6, SC-005 |
| C7 | As a guest, tap Orders → Sign in → sign in as a customer | Orders opens (not Home) | US1-7, navigation `from` |
| C8 | Open a product with 3 images and reviews | Swipe through the images with the indicator. Full-screen pinch zoom. Average rating to one decimal, the count, and reviews newest first with EAT dates. | US2-1/3, FR-007/008 |
| C9 | Open a product with 0 images and 0 reviews | Brand placeholder image; "No reviews yet" | US2-2/4 |
| C10 | Unpublish a product on the web, then open it from the stale Home list | "This product is no longer available" with a way back | US2-5, FR-011 |
| C11 | Related row and Add to cart | Related products open their pages. Add to cart says "coming soon" and is disabled when out of stock. | US2-6/7, FR-009/010 |
| C12 | Search: type "cable" at normal speed, watching the backend log | At most 2 `GET /api/catalog/products?q=…` requests, and the results match "cable" | US3-1, SC-003 |
| C13 | Search for a nonsense keyword | "No products match …" with hints | US3-2 |
| C14 | Filter by a top-level category, then by one of its sub-categories, then by TZS 5,000–20,000. Then try min > max. | Results narrow correctly, both price ends are included, chips show with "Clear all", and min > max is rejected with a message. | US3-3..6, FR-013/014 |
| C15 | Recent searches: search 3 keywords, restart the app, remove one, clear all, then sign out | The list survives the restart, newest first with no duplicates. Remove and Clear work. The list is empty after sign-out. | US3-7, FR-015 |
| C16 | Categories tab: expand a parent, open the parent listing, then a child listing, then search from the listing | Alphabetical tree. The parent listing includes the children's products. Search starts with the category pre-applied. | US4, FR-006 |
| C17 | Shops: list, search by part of a name, open the branded shop and the unbranded shop | Alphabetical list with logos or initials and product counts. The branded header uses the shop's colours with readable text; the unbranded one uses MangiMall colours. Only that shop's products are listed. | US5-1..3, FR-016/017 |
| C18 | Shop that's no longer approved, or a services-only shop | "This shop is no longer available"; "No products yet" | US5-4/5 |
| C19 | Deep links: `adb shell am start -a android.intent.action.VIEW -d https://mangimall.com/products/<id>`, with the app running and with it force-stopped. Repeat with `/shops/<id>` and with a deleted id. Then use Share on a product. | The right page opens each time. Back goes to Home. A deleted id shows "no longer available". The share sheet has the name and `https://mangimall.com/products/<id>`. | US6, FR-018/019, SC-007 |
| C20 | Regression: phase-001 V7 (reset the password on the web, so the next refresh ends the session) | Sign in with "Your session has ended…". "Browse without signing in" returns to Home as a guest. | navigation rule 3.2 |
| C21 | Leave Home and come back, then scroll back over images already loaded (watch the MinIO access log or the network inspector) | No new image downloads for images already shown | SC-006, FR-021 |
| C22 | Text scale 1.3× and dark mode on Home, product, search and shop screens | No overflow. Icon buttons are labelled. Tap targets are at least 48dp. | FR-022 |
| C23 | Rider signs in, then opens a product deep link | Stays in the rider shell (rule 5); catalog not shown | navigation rule 5 |

## Phase-001 expectations that change
- **V1** (fresh install): now lands on **Home** as a guest, not on Sign in.
- **V8** (sign out): now lands on Home as a guest. Secure storage is still empty, and so are recent searches.
- Update `integration_test/helpers.dart` (`launchSignedOut`, `signOut`), `auth_scenarios_test.dart`, `auth_flow_test.dart`, `session_soak_test.dart` and `test/app/router_redirect_test.dart` to match. Signing in from a guest state goes through the Account tab or the Home "Sign in" entry.

## Performance checks (on a physical mid-range phone, `--profile`)
- SC-001: Home's first products in 2 s or less and a product page in 1.5 s or less (stopwatch from tap to first content; take the median of 5).
- SC-002: Scroll 200 products. DevTools' performance overlay shows no jank frames above 16 ms during steady scrolling.
