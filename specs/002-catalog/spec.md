# Feature Specification: Product Catalog (Browse, Search, Product & Shop Pages)

**Feature Branch**: `002-catalog`

**Created**: 2026-12-14

**Status**: Draft

**Input**: User description: "002-catalog: Guests and signed-in customers (and vendors in Shop mode) browse the MangiMall product catalog on mobile. The Shop home tab shows category chips and a product grid with infinite scroll (page_size 20). Search by keyword with debounced input and recent searches stored on the device. Filter by category (tree) and price range. Product detail has an image carousel, price in TZS, stock status, shop link, average rating plus read-only reviews, and related products. There is a shop list and a shop profile with the shop's branding colours/logo and its products. Pull-to-refresh, skeleton loaders, empty/error/offline states, and image caching. Deep links /product/:id and /shop/:id. The "Add to cart" button is a placeholder (phase 003). Out of scope: services/bookings (phase 005), writing reviews (phase 004), vendor product management (phase 006)."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Browse products on the Home tab (Priority: P1)

A shopper opens the app and sees the Home tab. It shows a row of top-level category shortcuts and a grid of the newest products from approved shops. Each product card shows the product photo, name, price in shillings, shop name, rating and an "Out of stock" or "Only 3 left" marker where it applies. Scrolling to the bottom loads more products automatically until the catalog runs out. Pulling down refreshes the list.

**Why this priority**: browsing is the core of a marketplace and the entry point for every later phase (cart, checkout, orders). On its own it already lets people discover what MangiMall sells.

**Independent Test**: as a guest (no session) and as a signed-in customer, against a backend seeded with more than 20 published products. Scroll the Home grid to the end and check that every product appears exactly once, the prices read like `TZS 12,500`, and pull-to-refresh shows newly published products.

**Acceptance Scenarios**:

1. **Given** the catalog has published products, **When** the shopper opens Home, **Then** placeholder cards appear while loading, then the first page of products appears, newest first.
2. **Given** more products exist than are shown, **When** the shopper scrolls near the end of the grid, **Then** the next page is appended without a full-screen reload, and no product is duplicated.
3. **Given** every product has been loaded, **When** the shopper reaches the end, **Then** the grid shows a quiet end-of-list marker and makes no further requests.
4. **Given** a product is out of stock, **When** its card is shown, **Then** it is visibly marked "Out of stock"; a product the server flags as low stock is marked with its remaining count, e.g. "Only 3 left".
5. **Given** the catalog is empty, **When** Home loads, **Then** a friendly empty state is shown instead of a blank grid.
6. **Given** the device is offline, **When** Home loads, **Then** an offline error with Retry is shown, and Retry loads the products once the connection is back.
7. **Given** a guest (not signed in), **When** they tap the Orders tab, **Then** they see a prompt to sign in, and after signing in they return to Orders.

---

### User Story 2 - View a product (Priority: P1)

The shopper taps a product and sees its page: swipeable photos (which can be opened full screen), name, price, stock status, category, description, the shop it belongs to (with logo, tappable), the average rating with the number of reviews, the reviews themselves (newest first, read-only), and a "You may also like" row of related products. An "Add to cart" button is visible but tells the shopper that the cart is coming soon. It is disabled when the product is out of stock.

**Why this priority**: the product page is where a buying decision is made. Phase 003 (cart) attaches directly to it.

**Independent Test**: open a product with several images and reviews and another with none. Check the photo carousel, the rating summary, the "No reviews yet" state, the related row, and that tapping the shop opens the shop's page.

**Acceptance Scenarios**:

1. **Given** a published product with 3 images, **When** the shopper opens it, **Then** they can swipe through the 3 images, see a position indicator, and open any image full screen with pinch-to-zoom.
2. **Given** a product without images, **When** it is shown, **Then** a branded placeholder image is used, on both the card and the page.
3. **Given** a product with reviews, **When** the page loads, **Then** it shows the average rating (one decimal place), the review count, and each review's reviewer display name, star rating, comment (if any) and date.
4. **Given** a product without reviews, **When** the page loads, **Then** it shows "No reviews yet" and no rating stars.
5. **Given** a product that was unpublished or deleted, or whose shop is no longer approved, **When** the shopper opens it (from a stale list or a link), **Then** they see "This product is no longer available" with a way back, not an error.
6. **Given** related products exist, **When** the page loads, **Then** a horizontal "You may also like" row shows them, and tapping one opens that product.
7. **Given** any product, **When** the shopper taps "Add to cart", **Then** they are told the cart is coming soon, and nothing else happens.

---

### User Story 3 - Search and filter (Priority: P2)

The shopper taps the search bar and types a keyword. Results update shortly after they stop typing. They can narrow the results by category (including sub-categories) and by a minimum and/or maximum price. Their recent searches are remembered on the device for one-tap reuse, and they can clear them.

**Why this priority**: as the catalog grows, finding a specific item matters more than scrolling, but browsing (US1) already delivers value without it.

**Independent Test**: search for a known product name fragment, then apply a category and a price range. Check that the results match all the criteria, that clearing the filters restores the keyword-only results, and that the keyword appears in recent searches after the app is restarted.

**Acceptance Scenarios**:

1. **Given** the search screen, **When** the shopper types "cable" and pauses, **Then** products whose name or description contains "cable" (any letter case) are listed, and only one search is sent for the pause, not one per keystroke.
2. **Given** a keyword with no matches, **When** the results load, **Then** "No products match "…"" is shown, with a suggestion to check the spelling or clear the filters.
3. **Given** results are shown, **When** the shopper picks a top-level category, **Then** products in that category and in its sub-categories are shown; picking a sub-category narrows to just that one.
4. **Given** results are shown, **When** the shopper sets a price range of TZS 5,000 to TZS 20,000, **Then** only products priced within that range (both ends included) are shown.
5. **Given** a minimum price greater than the maximum, **When** the shopper tries to apply it, **Then** they are told the range is invalid, and the filter is not applied.
6. **Given** active filters, **When** the shopper views results, **Then** each active filter is shown as a removable chip, and a "Clear all" control resets them.
7. **Given** the shopper has searched before, **When** they open search with an empty box, **Then** up to 10 recent searches are listed, newest first, without duplicates, each removable, and with a "Clear" option for all.

---

### User Story 4 - Browse by category (Priority: P2)

From the Categories tab, or a category chip on Home, the shopper sees the product categories, expands a top-level category to see its sub-categories, and opens a product listing for any of them.

**Why this priority**: it is a main navigation path for shoppers who don't know a product name. The tab already exists as a placeholder in the customer shell.

**Independent Test**: open the Categories tab and expand a category with sub-categories. Open the parent listing, which includes products from the children, then open a child listing, which includes only that child's products.

**Acceptance Scenarios**:

1. **Given** product categories exist, **When** the shopper opens Categories, **Then** the top-level categories are listed alphabetically, each one expandable to its sub-categories.
2. **Given** a category is chosen, **When** its listing opens, **Then** it behaves like the Home grid (paging, refresh, empty, error), titled with the category name, and filtered to that category.
3. **Given** a category listing, **When** the shopper taps search, **Then** the search starts with that category already applied as a filter.

---

### User Story 5 - Discover shops (Priority: P3)

The shopper opens the list of shops (from Home or from a product's shop link), sees each approved shop with its logo, name, short description and number of products, can search shops by name, and opens a shop profile. The profile is decorated with the shop's own colours and logo, shows its description, and lists that shop's products with the same paging grid.

**Why this priority**: shop pages build trust in individual sellers and support repeat purchases, but shoppers can buy without them.

**Independent Test**: open the shop list, search a shop by part of its name, open it, and check that its colours and logo are shown and that only its products are listed.

**Acceptance Scenarios**:

1. **Given** approved shops exist, **When** the shopper opens Shops, **Then** they are listed alphabetically with logo (or initials), name, description excerpt and product count, paged as the shopper scrolls.
2. **Given** a shop has set brand colours, **When** its profile opens, **Then** the header uses those colours, and text stays readable. A shop with no colours uses MangiMall's.
3. **Given** a shop profile, **When** it loads, **Then** only products from that shop are listed.
4. **Given** a shop that is no longer approved, **When** its profile is opened from a link, **Then** "This shop is no longer available" is shown.
5. **Given** a shop that only offers services (0 products), **When** its profile loads, **Then** it says the shop has no products yet. Services are not shown in this phase.

---

### User Story 6 - Open shared product and shop links (Priority: P3)

A shopper taps a MangiMall product or shop link (the website addresses `https://mangimall.com/products/<id>` and `https://mangimall.com/shops/<id>`, for example one shared by a friend), and the app opens directly on that product or shop. Without the app installed, the same link opens the website. The shopper can share a product or shop from its page.

**Why this priority**: sharing drives organic growth, but it builds on the pages from US2 and US5.

**Independent Test**: with the app installed, open a product link and a shop link from outside the app, both while signed in and while the app is closed, and check that the right page opens with a back route to Home.

**Acceptance Scenarios**:

1. **Given** the app is installed (signed in or not), **When** they open a product link, **Then** the app opens that product's page, and Back goes to Home.
2. **Given** the app was closed, **When** a shop link is opened, **Then** the app starts normally (splash, session restore) and then shows that shop.
3. **Given** a product page, **When** the shopper taps Share, **Then** the device share sheet opens with the product's name and its website address (`https://mangimall.com/products/<id>`).
4. **Given** a link to a product that no longer exists, **When** it is opened, **Then** the "no longer available" state from US2 is shown.

### Edge Cases

- A price changes or a product goes out of stock between the list and the detail page: the detail page shows the server's current values.
- A product disappears between pages while paging: paging continues without crashing or showing duplicates.
- A slow connection: placeholder cards stay visible, and after the 15-second request timeout an error with Retry is shown. Images that fail to load show the placeholder instead of a broken image.
- Very long names or descriptions, and large text sizes: names are truncated on cards (two lines) and shown in full on the page, without overflow at 1.3× text scale.
- Prices with decimals from the server are shown as whole shillings.
- Typing quickly in search: only the latest search's results are shown, never a slower, older response.
- A shop logo or product image URL that the device can't reach (for example a dev media host): the placeholder or initials are shown.
- A vendor in Shop mode browses their own shop's products: they appear like any others. There are no management actions here (phase 006).
- A vendor in Seller mode opens a product or shop link: they land on their Seller home, and can switch to Shop mode to browse.
- An expired session while browsing: catalog content keeps loading without a sign-in prompt, and the session handling from phase 001 applies elsewhere.

## Clarifications

### Session 2026-12-14

- Q: Can people who are not signed in browse the catalog? → A: Yes. Guests land on the catalog Home with a Sign in entry; sign-in is needed only for the cart/checkout, orders and the account.
- Q: Which link addresses open products and shops in the app? → A: The website's own addresses, `https://mangimall.com/products/<id>` and `https://mangimall.com/shops/<id>`. Without the app, the link opens the website.
- Q: Which tabs does a guest see? → A: The same 5 tabs as a customer (Home, Categories, Cart, Orders, Account). Cart, Orders and Account show sign-in prompts.
- Q: Does search find shops as well as products? → A: Products only. Shops are searched from the shop list.
- Q: How do product cards show low stock? → A: The exact count ("Only 3 left") when the server flags low stock.

## Requirements *(mandatory)*

### Functional Requirements

**Access**

- **FR-001**: The catalog (Home grid, categories, search, product pages, shops, links) MUST be available to everyone: guests with no session, signed-in customers, and vendors in Shop mode. A guest who launches the app MUST land on the catalog Home, using the same tab bar as a customer, with a visible "Sign in" entry, and not on the Sign in screen. Riders and administrators keep their phase 001 destinations. The catalog MUST NOT require or attach a session, so an expired or missing session never blocks browsing.
- **FR-002**: The app MUST show only what the server returns as visible (published products from approved shops). It MUST NOT filter or reveal hidden items on its own.

**Browsing (US1, US4)**

- **FR-003**: The Home tab MUST show the top-level product categories as shortcuts and a grid of products, newest first, loading 20 at a time as the shopper scrolls, until no more remain.
- **FR-004**: Each product card MUST show the image (or placeholder), the name (at most 2 lines), the price as whole Tanzanian shillings (`TZS 12,500`), the shop name, the average rating and review count when there are reviews, and an "Out of stock" marker or, when the server flags low stock, "Only N left" using the server's remaining quantity.
- **FR-005**: Every product list MUST support pull-to-refresh, which reloads from the first page.
- **FR-006**: The Categories tab MUST list the top-level product categories alphabetically, each expandable to its sub-categories, and open a product listing for any category. A top-level category's listing includes its sub-categories' products.

**Product page (US2)**

- **FR-007**: The product page MUST show all images in a swipeable carousel with a position indicator and full-screen viewing with zoom, plus the name, price, stock status (in stock / out of stock), category, description and the shop (logo and name, opening the shop's profile).
- **FR-008**: The product page MUST show the average rating to one decimal place, the review count, and every review (reviewer display name, stars, comment if present, date in East Africa time), newest first. With no reviews, it MUST show "No reviews yet". Writing reviews is out of scope.
- **FR-009**: The product page MUST show related products in a horizontal row when the server returns any, and hide the row otherwise.
- **FR-010**: The product page MUST show an "Add to cart" button that only tells the shopper the cart is coming soon. It MUST be disabled for out-of-stock products.
- **FR-011**: A product or shop that is not found MUST show a "no longer available" state with a way back, not a generic error.

**Search and filters (US3)**

- **FR-012**: Search MUST match the keyword against product names and descriptions, regardless of letter case, and send a request only after the shopper pauses typing (about 400 ms). Responses for older keywords MUST be discarded. Search covers products only; shops are searched from the shop list (FR-016).
- **FR-013**: Shoppers MUST be able to filter by one category (top-level or sub-category) and by a minimum and/or maximum price (whole shillings, both ends included), combined with the keyword. Active filters MUST be shown as removable chips with "Clear all".
- **FR-014**: An invalid price range (minimum greater than maximum, or a negative value) MUST be rejected with a message and not applied.
- **FR-015**: The app MUST remember up to 10 recent search keywords on the device only, newest first and without duplicates. Each can be removed, and all can be cleared. They are cleared on sign-out and when the session ends.

**Shops (US5)**

- **FR-016**: The shop list MUST show approved shops alphabetically, 20 at a time, with logo (or initials), name, description excerpt and product count. It MUST be searchable by shop name or description.
- **FR-017**: The shop profile MUST show the shop's logo, name and description, use the shop's brand colours for its header when set (falling back to MangiMall's while keeping text readable), and list only that shop's products with the same paging behaviour as Home.

**Links and sharing (US6)**

- **FR-018**: The app MUST open product links (`https://mangimall.com/products/<id>`) and shop links (`https://mangimall.com/shops/<id>`) on the right page, whether it is running or closed. The normal start-up and session rules still apply, and Back leads to Home.
- **FR-019**: Product and shop pages MUST offer Share, which opens the device share sheet with the name and the website address used in FR-018.

**States and resilience**

- **FR-020**: Every catalog screen MUST have a loading state (placeholder shapes, not a bare spinner), an empty state, and an error state with Retry. Offline errors must say the device is offline.
- **FR-021**: Images MUST be cached on the device, so that revisiting a list or page does not download them again, and a failed image MUST fall back to a placeholder.
- **FR-022**: All catalog screens MUST follow the phase 001 accessibility rules: ≥48dp tap targets, labelled icon-only buttons, no overflow at 1.3× text scale, and support for both light and dark themes.

### Key Entities

- **Category**: a product category with a display name and a unique short name used for filtering. It can have sub-categories (one level deep). Only product categories are shown.
- **Product summary**: what a card needs. Id, name, price, category, in-stock and low-stock flags, remaining quantity, shop name and logo, thumbnail image, average rating and review count.
- **Product detail**: the full product. Id, name, description, price, category, stock status, shop (id, name, logo, brand colours), ordered images, average rating, review count and the list of reviews.
- **Review (read-only)**: reviewer display name, rating 1–5, optional comment, date.
- **Shop**: id, name, description, logo, primary and accent brand colours, kind of business, and counts of published products and services.
- **Recent search**: a keyword stored only on the device, with when it was last used.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a mid-range Android phone over 4G, the first products on Home appear within 2 seconds of the tab opening, and a product page's content appears within 1.5 seconds of tapping a card.
- **SC-002**: Scrolling through 200 products loads every page with no duplicates or gaps, and scrolling stays smooth (no visible stutter) on a mid-range phone.
- **SC-003**: Typing a 6-letter keyword at normal speed sends at most 2 search requests, and the results shown always match the final keyword.
- **SC-004**: In a test with 5 shoppers, at least 4 find a named product by search or category within 30 seconds, without help.
- **SC-005**: Every catalog screen shows a loading state, an empty state and an offline state with a working Retry when tested with the network turned off.
- **SC-006**: Revisiting a list already viewed in the session downloads no product images again.
- **SC-007**: 100% of product and shop links tested open the correct page, from both a running and a closed app.

## Assumptions

- The order is newest first for products and alphabetical for shops and categories. The server offers no other sorting, so there are no sort options in this phase.
- No catalog data is cached for offline use apart from images. Offline, screens show the offline state with Retry.
- Low stock is decided by the server. Cards show "Only N left" from the server's low-stock flag and quantity; the product page shows only in stock / out of stock, because the server does not give a count there.
- Price filters accept whole shillings only.
- Shared links are the website's addresses (`/products/<id>`, `/shops/<id>`). Setting up verified app links on the website domain is a release task (phase 008). In this phase, links are tested with adb (`am start -a android.intent.action.VIEW -d https://mangimall.com/products/<id>`).
- Riders keep their phase 001 shell (Deliveries, Account) without catalog access.
- Services and service bookings, writing reviews, wishlists and vendor product management are out of scope (phases 005, 004, later and 006).
- The phase 001 network client, error messages, theme and role shells are reused. The Customer shell's Home and Categories tabs become real; Cart and Orders stay placeholders. A guest gets the same 5-tab customer shell: Cart and Orders show a "Sign in to …" prompt (Cart becomes the guest cart in phase 003), and Account offers Sign in / Create account. This changes the phase 001 rule that sessionless users start on Sign in (phase 001 V1).
- Media hosts must be reachable from the device. In dev this needs the same workaround noted in phase 001 (V16).
