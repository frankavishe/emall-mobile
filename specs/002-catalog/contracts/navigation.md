# Contract: Navigation, guest access and deep links (extends 001)

This extends `specs/001-foundation-auth/contracts/navigation.md`. Rules 1, 2, 4 and 5 keep their meaning, with the `from` additions below. **Rule 3 changes**, so guests can browse. `authRedirect` stays a pure function and is fully table-tested in `test/app/router_redirect_test.dart`. Guards are UX only (Constitution I).

## New and changed routes
| Path | Screen | Placement |
|---|---|---|
| `/shop/home` | **Home**: category chips and the product grid (was a placeholder) | shell tab 1 |
| `/shop/categories` | **Categories**: an expandable tree (was a placeholder) | shell tab 2 |
| `/shop/cart`, `/shop/orders` | Placeholder when signed in; `SignInPrompt` for a guest | shell tabs 3–4 |
| `/shop/account` | `AccountScreen` when signed in; `SignInPrompt` for a guest | shell tab 5 |
| `/categories/:slug?name=` | The product listing for a category | top-level, pushed |
| `/search?category=` | Search with recent searches, the filter sheet and results | top-level, pushed |
| `/products/:id` | Product page | top-level, pushed; deep link |
| `/products/:id/images?i=` | Full-screen image viewer | top-level, pushed |
| `/shops` | Shop list with search | top-level, pushed |
| `/shops/:id` | Shop profile and its products | top-level, pushed; deep link |
| `/sign-in?from=` | Sign in, which now also takes `from`, plus "Browse without signing in" | unchanged path |
| `/splash?from=` | Splash, which now keeps `from` | unchanged path |

**Terminology**: "Shop mode" in the spec is `AppMode.shopper` in code; "Seller mode" is `AppMode.seller`.

**Public catalog routes** (the `Routes.publicCatalog` set): `/shop/home`, `/shop/categories`, `/shop/cart`, `/shop/orders`, `/shop/account`, `/categories/*`, `/search`, `/products/*`, `/shops` and `/shops/*`.

A `from` value is accepted only if it is a relative path (it starts with `/` and not `//`) that matches a known route. Anything else is dropped.

## Redirect rules (in order)
1. `unknown` or `offlineRestore` → `/splash`. If the current location isn't the splash, the redirect carries it: `/splash?from=<location>`. **(changed: keeps `from`)**
2. `adminBlocked` → `/admin-blocked`. (Unchanged.)
3. `unauthenticated(reason)`: **(changed)**
   1. On a public auth route, allow it.
   2. If `reason ∈ {sessionEnded, passwordReset}` → `/sign-in?reason=…`. This keeps phase-001 V7. "Browse without signing in" resets the reason to `none`.
   3. On a public catalog route, allow it.
   4. On `/splash?from=X` where X is a public catalog route → `X`.
   5. Otherwise → `/shop/home`.
4. `authenticated`, on an auth route or `/splash`:
   - If it carries `from=X` and X fits the user (rule 5's check) → `X`. **(new)**
   - Otherwise → `homeFor(user, mode)`.
5. `authenticated`, on a route that doesn't fit → `homeFor(user, mode)`. `_fits` gains: the catalog routes (`/categories/*`, `/search`, `/products/*`, `/shops*`) fit exactly when `/shop/*` fits. That means not a rider, and either not a vendor or a vendor in shopper mode.

## Truth table (path class × state)
"stay" means no redirect. H = `homeFor`.

| Path \ state | guest (reason none/signedOut) | guest (sessionEnded/passwordReset) | customer | vendor (shopper) | vendor (seller) | rider |
|---|---|---|---|---|---|---|
| `/splash` (no from) | `/shop/home` | `/sign-in?reason` | H | H | H | H |
| `/splash?from=/products/7` | `/products/7` | `/sign-in?reason` | `/products/7` | `/products/7` | H | H |
| `/sign-in`, `/register*`, `/forgot-password`, `/reset-password` | stay | stay | H (or `from` if it fits) | H (or `from`) | H (or `from`) | H (or `from`) |
| `/shop/home`, `/shop/categories` | stay | `/sign-in?reason` | stay | stay | H | H |
| `/shop/cart`, `/shop/orders`, `/shop/account` | stay (`SignInPrompt`) | `/sign-in?reason` | stay | stay | H | H |
| `/categories/*`, `/search`, `/products/*`, `/shops*` | stay | `/sign-in?reason` | stay | stay | H | H |
| `/seller/*` | `/shop/home` | `/sign-in?reason` | H | H | stay | H |
| `/rider/*` | `/shop/home` | `/sign-in?reason` | H | H | H | stay |
| `/verify-email`, `/account/edit` | `/shop/home` | `/sign-in?reason` | stay | stay | stay | stay |
| `/admin-blocked` (state adminBlocked) | n/a (rule 2 always wins) | n/a | n/a | n/a | n/a | n/a |

## Guest sign-in prompt
`SignInPrompt(title, message)` replaces the guest's Cart, Orders and Account tab bodies:
- Cart: "Sign in to use your cart". Orders: "Sign in to see your orders". Account: "Sign in or create an account".
- It has a "Sign in" button (`/sign-in?from=<current tab path>`) and a "Create account" button (`/register`).
- "Create account" does not carry `from`: after registering, the new customer lands on Home. This is intended; US1-7 only covers signing in.
- After a successful sign-in, rule 4 sends the user back to `from` if it fits. A vendor (who starts in Seller mode) or a rider doesn't fit `/shop/*`, so they go to H.

## Deep links
| Incoming URL | Route |
|---|---|
| `https://mangimall.com/products/<id>` (or `www.`) | `/products/<id>` |
| `https://mangimall.com/shops/<id>` (or `www.`) | `/shops/<id>` |
| A non-numeric `<id>` | The route opens and shows "no longer available" |

- **Android**: an `intent-filter` on `MainActivity` (VIEW, DEFAULT, BROWSABLE; `https`; both hosts; path prefixes `/products/` and `/shops/`; `autoVerify="false"` in this phase).
- **iOS**: Associated Domains and Universal Links are deferred to phase 008. Until then, links on iOS open the website.
- **Cold start**: the URL → rule 1 `/splash?from=/products/<id>` → after restore, rules 3.4 / 4 send the user to the page.
- **Back from a root detail page**: when `context.canPop()` is false, the AppBar back button and the system back gesture call `context.go('/shop/home')`.

## Shell UI rules (additions)
- On the Home AppBar: a search field (taps open `/search`) and a "Shops" action (`/shops`).
- A guest sees a "Sign in" text button in the Home AppBar (FR-001's visible entry). The unverified-email banner is never shown to guests.
- In Account, a vendor's "Switch to selling" is unchanged. Switching while on a catalog route goes to `/seller/home` (rule 5).
