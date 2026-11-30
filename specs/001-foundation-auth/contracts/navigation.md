# Contract: Navigation & Guards (UI contract)

Navigation uses go_router. A single `redirect` function is driven by `AuthState` and `AppMode` (see [data-model.md](../data-model.md)). Guards are UX only: the server enforces every permission (Constitution I).

## Routes
| Path | Screen | Access |
|---|---|---|
| `/splash` | Splash / session restore / offline-restore retry | always (initial) |
| `/sign-in` | Sign in (`?email=` prefill, `?reason=sessionEnded\|passwordReset`) | unauthenticated |
| `/register` | Choose account type (Customer / Vendor; never Rider) | unauthenticated |
| `/register/customer` | Customer registration | unauthenticated |
| `/register/vendor` | Vendor registration (incl. business type) | unauthenticated |
| `/forgot-password` | Request reset code | unauthenticated |
| `/reset-password?email=` | Enter code + new password | unauthenticated |
| `/admin-blocked` | "Administration is available on the MangiMall website" | adminBlocked |
| `/verify-email` | Enter 6-digit code, resend (60 s cooldown) | authenticated |
| `/shop/home`, `/shop/categories`, `/shop/cart`, `/shop/orders`, `/shop/account` | Customer shell tabs (only Account is real in this phase) | authenticated, mode = shopper |
| `/seller/home`, `/seller/account` | Vendor shell: shop status list, locked tools | authenticated, isVendor, mode = seller |
| `/rider/home`, `/rider/account` | Rider shell placeholder | authenticated, isRider |
| `/account/edit` | Edit name/phone/avatar | authenticated |

## Redirect rules (in order)
1. `unknown` or `offlineRestore` → `/splash`.
2. `adminBlocked` → `/admin-blocked`.
3. `unauthenticated`:
   - On a public auth route, allow it.
   - Otherwise go to `/sign-in`, carrying the `reason` if there is one.
4. `authenticated` and on an auth route or `/splash` → go to the home for the role:
   - `isRider` → `/rider/home`
   - `isVendor` and mode is seller → `/seller/home`
   - otherwise → `/shop/home`
5. `authenticated` and on a route that doesn't fit the role or mode → go to that role's home. For example, a rider opening `/shop/*`, or a non-vendor opening `/seller/*`.

## Shell UI rules
- **Unverified email banner:** shown at the top of every authenticated shell while `!isEmailVerified`. It links to `/verify-email` and can be dismissed for the current app session.
- **Vendor switching:** in vendor Account, "Switch to shopping" sets mode to shopper and goes to `/shop/home`. In customer Account, vendors see "Switch to selling".
- **Sign out:** in every Account screen, shows a confirm dialog, then sign out.
- **Offline banner:** a global overlay shown above all routes.
