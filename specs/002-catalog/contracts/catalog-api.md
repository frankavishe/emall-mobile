# Contract: Catalog API as the mobile app uses it

**Source of truth**:
- `emall/backend/apps/catalog/{urls,views,serializers}.py`
- `emall/backend/apps/feedback/serializers.py` (`ReviewDisplaySerializer`)
- `emall/backend/apps/vendors/serializers.py` (`shop_logo_url`)

The design contracts are `emall/specs/002-product-catalog/contracts/catalog-api.md`, `006-homepage-navigation/contracts/homepage-api.md` and `005-product-feedback/contracts/feedback-api.md`. Where the code goes beyond them, the differences are marked **(beyond 002 contract)**.

**Client rules (all endpoints)**:
- Base `${Env.apiBaseUrl}`, for example `http://10.0.2.2:8000/api/`. Paths have **no trailing slash**.
- Sent through `publicApiClient` (research R1), with `X-Client: mobile` and `Accept: application/json`, and **no `Authorization` header**. All endpoints are `AllowAny`.
- Visibility is enforced by the server: products must be published and not deleted, and shops `APPROVED`. The client never filters for visibility.
- These GETs are idempotent, so `RetryInterceptor` may retry them on timeouts or connection errors.
- Paginated responses have the shape `{count, next, previous, results}`. `page` starts at 1, and `page_size` is 1–24 (the app sends 20). `next == null` means the end of the list.
- Media URLs are absolute (`request.build_absolute_uri`). In dev they point at `localhost:9000` (see quickstart).

## 1. `GET catalog/categories?kind=PRODUCT`
- Not paginated: a plain array of top-level categories, alphabetical, each with alphabetical `children`.
```json
[ { "name": "Electronics", "slug": "electronics",
    "children": [ { "name": "Phones", "slug": "phones" } ] } ]
```
- The app always sends `kind=PRODUCT`, which is also the default. Service categories are phase 005.

## 2. `GET catalog/products`
- **Query parameters**, all optional and combinable:

  | Param | Meaning |
  |---|---|
  | `q` | Case-insensitive match on `name` OR `description` |
  | `category` | A category slug. A **top-level slug also matches products in its sub-categories**. |
  | `min_price`, `max_price` | Inclusive. The app sends whole numbers. |
  | `shop` | A shop id. A value that isn't a number returns an empty result. **(beyond 002 contract)** |
  | `page`, `page_size` | Pagination (`page_size` from spec 006) |

- **Order**: newest first (`-created_at`). There is no sort parameter.
- `results[]` item:
```json
{ "id": 1, "name": "USB-C Cable", "price": "9500.00", "category": "phones",
  "in_stock": true, "stock_quantity": 3, "low_stock": true,
  "shop_name": "Kofi's Electronics", "shop_logo_url": "http://…/shops/logos/x.png",
  "thumbnail_url": "http://…/products/1/a.jpg",
  "average_rating": 4.5, "review_count": 2 }
```
- These fields go beyond the 002 contract: `stock_quantity`, `low_stock`, `shop_logo_url`, `average_rating` and `review_count` (the last two from spec 005).
- `category` is a slug or `null`, and `thumbnail_url` or `shop_logo_url` may be `null`. `low_stock` is computed by the server: 0 < qty ≤ `LOW_STOCK_THRESHOLD`.
- An empty result (`count: 0`) is a normal `200`.

## 3. `GET catalog/products/{id}`
```json
{ "id": 1, "name": "USB-C Cable", "description": "1m braided cable",
  "price": "9500.00",
  "category": { "name": "Phones", "slug": "phones", "parent": "electronics" },
  "stock_status": "in_stock",
  "shop": { "id": 5, "name": "Kofi's Electronics", "business_type": "GOODS",
            "logo_url": null, "primary_color": "#0f2a4a", "accent_color": "" },
  "images": [ { "id": 1, "url": "http://…/products/1/a.jpg", "position": 0 } ],
  "average_rating": 4.5, "review_count": 2,
  "reviews": [ { "id": 9, "customer_display_name": "Ama O.", "rating": 5,
                 "comment": "Works great.", "created_at": "2026-09-20T08:00:00Z" } ] }
```
- `stock_status` is `"in_stock"` or `"out_of_stock"`. No count is given.
- `category` may be `null`. `parent` is a slug or `null`.
- `primary_color` and `accent_color` are `#RRGGBB` or `""`.
- `reviews` holds **all** reviews, newest first. An empty array goes with `average_rating: null` and `review_count: 0`.
- `404` means the product doesn't exist, isn't published, or its shop isn't approved. All cases give the same response, and the app maps it to `CatalogNotFound`, shown as "no longer available".

## 4. `GET catalog/products/{id}/related` **(beyond 002 contract)**
- Not paginated: a plain array of **up to 8** items, in the same shape as a §2 `results[]` item.
- Ranked by same category, then the same parent family, then the same shop. Newest first within each group.
- `404` under the same conditions as §3. On the product page, a failure or an empty array hides the "You may also like" row. It never blocks the page.

## 5. `GET catalog/shops` **(beyond 002 contract)**
- Paginated. The only query parameter is `q` (shop name OR description, case-insensitive), plus `page`/`page_size`.
- **Order**: alphabetical by name. Only `APPROVED` shops are included.
- `results[]` item:
```json
{ "id": 5, "name": "Kofi's Electronics", "business_type": "GOODS",
  "logo_url": null, "primary_color": "#0f2a4a", "accent_color": "#2dd4bf",
  "description": "Phones and accessories", "product_count": 12, "service_count": 0 }
```

## 6. `GET catalog/shops/{id}` **(beyond 002 contract)**
```json
{ "id": 5, "name": "Kofi's Electronics", "business_type": "GOODS",
  "logo_url": null, "primary_color": "#0f2a4a", "accent_color": "#2dd4bf",
  "description": "Phones and accessories" }
```
- There are no counts here. The shop's products come from §2 with `shop=<id>`.
- `404` means the shop doesn't exist or isn't approved. The app shows "This shop is no longer available".

## Error handling (all endpoints)

| Response | App behaviour |
|---|---|
| `404` on §3, §4 or §6 | `CatalogNotFound` → the "no longer available" state (§4: hide the row) |
| Connection error or timeout | `ApiException` offline message, the offline banner, and Retry |
| `429` | The friendly throttling message (phase 001, FR-036) with Retry |
| `5xx` | The generic error with Retry |
| A cancelled request (superseded search) | Ignored; not shown |

## Endpoints the app does **not** use in this phase
- Service catalog (`bookings_catalog_urlpatterns`): phase 005.
- Writing reviews (`POST/DELETE feedback/products/{id}/review`): phase 004.
- Vendor product management (`vendor/products*`): phase 006.
