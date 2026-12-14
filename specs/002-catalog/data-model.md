# Data Model: Product Catalog (client side)

All models are immutable (freezed). DTOs (`lib/features/catalog/data/dto/catalog_dtos.dart`) mirror the JSON exactly (snake_case, via `@JsonKey`). The repository maps them to the domain models below. The wire shapes are in [contracts/catalog-api.md](./contracts/catalog-api.md).

## Money and ratings
- **Price** is kept as the server's decimal **string** (for example `"12500.00"`) in DTOs. The domain stores it as `int priceTzs`, rounded half up to whole shillings at mapping time (R8). It is displayed only through `formatTzs`.
- **Average rating** is `double?`. `null` means no reviews. It's shown to 1 decimal place.

## Category
| Field | Type | Source | Notes |
|---|---|---|---|
| `slug` | String | `slug` | Unique; used as the `category` filter value |
| `name` | String | `name` | Display |
| `children` | List<Category> | `children[]` (`{name, slug}`) | One level only; empty for leaves and for children themselves |

- Derived: `isTopLevel` (it comes from the root array).
- Top-level categories and children both arrive alphabetically from the server and are kept in that order.

## ProductSummary (cards and grids; list and related endpoints)
| Field | Type | Source |
|---|---|---|
| `id` | int | `id` |
| `name` | String | `name` |
| `priceTzs` | int | `price` (decimal string) |
| `categorySlug` | String? | `category` (slug or null) |
| `inStock` | bool | `in_stock` |
| `stockQuantity` | int | `stock_quantity` (0 when null) |
| `lowStock` | bool | `low_stock` |
| `shopName` | String | `shop_name` |
| `shopLogoUrl` | String? | `shop_logo_url` |
| `thumbnailUrl` | String? | `thumbnail_url` |
| `averageRating` | double? | `average_rating` |
| `reviewCount` | int | `review_count` |

- Derived `stockBadge`:
  - `outOfStock` when `!inStock`
  - `lowStock(n)` when `lowStock`, shown as "Only n left"
  - otherwise `none`
- Identity: `id`. List de-duplication uses it.

## ProductDetail (product page)
| Field | Type | Source |
|---|---|---|
| `id` | int | `id` |
| `name`, `description` | String | `name`, `description` |
| `priceTzs` | int | `price` |
| `category` | CategoryRef? | `category` `{name, slug, parent}` (`parent` is the parent's slug or null) |
| `inStock` | bool | `stock_status == "in_stock"` |
| `shop` | ShopRef | `shop` `{id, name, business_type, logo_url, primary_color, accent_color}` |
| `images` | List<ProductImage> | `images[]` `{id, url, position}`, sorted by `position` |
| `averageRating` | double? | `average_rating` |
| `reviewCount` | int | `review_count` |
| `reviews` | List<Review> | `reviews[]`, newest first as received |

- The page doesn't show a stock count, because the detail response has none (spec Assumptions).

## Review (read-only)
| Field | Type | Source |
|---|---|---|
| `id` | int | `id` |
| `authorName` | String | `customer_display_name` (already "First L.") |
| `rating` | int (1–5) | `rating` |
| `comment` | String? | `comment` (an empty string maps to null) |
| `createdAt` | DateTime (UTC) | `created_at`, shown with `formatEat` |

## Shop
**ShopRef** is embedded in the product detail. **ShopProfile** comes from shop detail. **ShopSummary** comes from the shop list.

| Field | Type | Source | In |
|---|---|---|---|
| `id` | int | `id` | all |
| `name` | String | `name` | all |
| `businessType` | enum {goods, services} | `business_type` (`GOODS` or `SERVICES`; unknown values map to goods) | all |
| `logoUrl` | String? | `logo_url` | all |
| `primaryColor`, `accentColor` | Color? | `primary_color`, `accent_color` (`""` or an invalid value maps to null, R9) | all |
| `description` | String | `description` | Profile, Summary |
| `productCount`, `serviceCount` | int | `product_count`, `service_count` | Summary |

- Derived `initials`, from the first letters of the first two words. It's used when there is no logo or the logo fails to load.

## ProductQuery (the key for every product listing)
| Field | Type | Rule |
|---|---|---|
| `q` | String? | Trimmed. Empty means null. |
| `categorySlug` | String? | |
| `minPrice`, `maxPrice` | int? | Whole shillings, ≥ 0. If both are set, `minPrice ≤ maxPrice` (FR-014). |
| `shopId` | int? | Set only by the shop profile |

- Equality is by value (freezed), so it works as a Riverpod family key.
- `ProductQuery.validate(min, max)` returns `PriceRangeError.{negative, minAboveMax}` or null. The filter sheet blocks Apply on an error.
- `toQueryParameters()` returns only the non-null values, plus `page` and `page_size=20`.
- `isFiltered` is true when the category or either price is set. It drives the chips and "Clear all".

## Paged<T> (the state of a list)
| Field | Type | Notes |
|---|---|---|
| `items` | List<T> | Appended in order, unique by id |
| `nextPage` | int? | null means the end of the list (from `next == null`) |
| `total` | int | `count` |
| `loadingMore` | bool | |
| `moreError` | Object? | Shown as a "Couldn't load more · Retry" row at the bottom |

**State transitions** (`PagedProducts` / `PagedShops` notifier):

```
AsyncLoading (first page, skeletons)
  ├─ ok, count 0      → AsyncData(items: [])                → empty state
  ├─ ok               → AsyncData(items, nextPage)
  └─ error            → AsyncError                          → full-screen error + Retry
AsyncData(nextPage != null) --loadMore()--> loadingMore=true
  ├─ ok   → items += page (deduped), nextPage = next or null, loadingMore=false
  └─ err  → moreError = e, loadingMore=false  --retryMore()--> loadingMore=true
AsyncData --refresh()--> (keeps the old data visible) → page 1 replaces items
AsyncData(nextPage == null) → end marker; loadMore() is a no-op
```

## Not found
`CatalogRepository` maps a `404` from product, related or shop detail to `CatalogNotFound`, a subtype of `ApiException`. The screens render "This product/shop is no longer available" for it (FR-011). Any other error uses the standard `ApiException` message with Retry.

## RecentSearch (device only)
- Stored as a `List<String>` under the `shared_preferences` key `catalog.recent_searches`.
- Rules (FR-015):
  - trim, and ignore empty keywords
  - remove an existing case-insensitive match, then insert at index 0
  - keep at most 10
  - `remove(keyword)` removes one, and `clear()` removes all
  - cleared on sign-out and when the session ends (R5)
