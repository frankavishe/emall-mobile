# Contract: Backend endpoints consumed in Phase 001

**Canonical source:** `emall/specs/001-accounts-auth/contracts/auth-api.md` and the views in `emall/backend/apps/accounts/views.py`. This document lists only what the app calls and the **mobile-mode** differences. Mobile mode is defined in [mobile-token-mode.md](./mobile-token-mode.md).

## Request conventions
- **Base URL:** `{API_BASE_URL}`, for example `http://10.0.2.2:8000/api/`. Paths have **no trailing slash**.
- **Headers on every request:**
  - `X-Client: mobile`
  - `Accept: application/json`
  - `Authorization: Bearer <access>`, when signed in
- **Errors:** `{"detail": "..."}` or `{"<field>": ["msg", ...]}`. A `429` means the request was throttled.

## Endpoints
| # | Method & path | Auth | Request | Success | Errors the app handles | Spec |
|---|---|---|---|---|---|---|
| 1 | `POST auth/login` | – | `{email, password}` | `200 {access, refresh, user}` | `401` generic; `403` blocked (show detail); `429` | US1, FR-008/009 |
| 2 | `POST auth/register/customer` | – | `{name, email, password}` | `201 {access, refresh, user}` | `400` fields `email`, `password`, `name`; `429` | US3, FR-018 |
| 3 | `POST auth/register/vendor` | – | `{name, email, password, shop_name, business_type: GOODS\|SERVICES}` | `201` (new) or `200` (customer upgraded) `{access, refresh, user, shops}` | `400` fields `email`, `shop_name`, `password`; `429` | US4, FR-019 |
| 4 | `POST auth/refresh` | – | `{refresh}` | `200 {access, refresh}` (rotated) | `401` → end session | US2, FR-012/015 |
| 5 | `POST auth/logout` | – | `{refresh}` | `204` | any error is ignored and the device is still wiped | US2, FR-016 |
| 6 | `GET auth/me` | Bearer | – | `200 UserProfile (+ shops if vendor)` | `401` → refresh flow | US1/US7 |
| 7 | `PATCH auth/me` | Bearer | `{name?, phone?}` | `200 UserProfile` | `400` fields | US7, FR-033 |
| 8 | `PUT auth/me/avatar` | Bearer | multipart `avatar=<file>` | `200 UserProfile` | `400` `avatar` (size/type) | US7, FR-034 |
| 9 | `DELETE auth/me/avatar` | Bearer | – | `200 UserProfile` | – | US7, FR-034 |
| 10 | `POST auth/verify-email/request` | Bearer | – | `202 {detail}` | `429` | US5, FR-024 |
| 11 | `POST auth/verify-email/confirm` | – | `{email, code}` | `200 {detail: "Email verified." \| "Email already verified."}` | `400` generic detail; `429` | US5, FR-025 |
| 12 | `POST auth/password-reset/request` | – | `{email}` | `202 {detail}` (always the same) | `429` | US6, FR-026 |
| 13 | `POST auth/password-reset/confirm` | – | `{email, code, new_password}` | `200 {detail}` | `400` generic detail or `new_password` field; `429` | US6, FR-027 |
| 14 | `GET vendor/shops` | Bearer (vendor) | – | `200 [Shop]` (**not paginated**). Uses `id, name, status, status_reason, business_type, logo_url` | `403` → treat as no shops | US4, FR-029–031 |

## Response shapes the app relies on
```jsonc
// user (UserProfileSerializer)
{ "id": 12, "name": "Ama", "email": "ama@example.com", "phone": null,
  "avatar_url": null, "role": "CUSTOMER", "roles": ["CUSTOMER", "VENDOR"],
  "is_email_verified": false, "admin_role": null, "admin_role_label": null,
  "permissions": [], "date_joined": "2026-11-30T08:00:00Z", "last_login": null,
  "shops": [ { "id": 3, "name": "Ama's Shop", "status": "PENDING", "business_type": "GOODS",
               "logo_url": null } ]   // GET me only, vendors only
}
```

## Notes
- Login and registration also merge a guest cart via cookie. That has no effect in Phase 001, which has no guest cart; it is revisited in Phase 003.
- An Administrator login succeeds on the server. The app then calls `auth/logout` with the received refresh token, wipes the device, and shows the AdminBlocked screen (FR-011).
