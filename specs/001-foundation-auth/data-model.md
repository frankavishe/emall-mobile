# Data Model: Foundation & Authentication (client side)

All of these are client-side immutable models (freezed). Backend field names come back in snake_case and are mapped to camelCase via json_serializable `fieldRename: snake`. The source of truth is the backend serializers in `emall/backend/apps/accounts/serializers.py` and `emall/backend/apps/vendors/serializers.py`.

## UserProfile
Mirrors `UserProfileSerializer`, plus the vendor-only `shops` from `GET /api/auth/me`.

| Field | Type | Notes |
|---|---|---|
| id | int | |
| name | String | non-empty |
| email | String | lowercase |
| phone | String? | editable |
| avatarUrl | String? | absolute URL, or null |
| role | UserRole | the stored role: CUSTOMER, RIDER or ADMINISTRATOR. Vendors are stored as CUSTOMER |
| roles | List\<UserRole\> | **routing source**: `[CUSTOMER]`, `[CUSTOMER, VENDOR]`, `[RIDER]` or `[ADMINISTRATOR]` |
| isEmailVerified | bool | |
| shops | List\<ShopSummary\> | present only when `roles` contains VENDOR. Defaults to an empty list |
| dateJoined | DateTime | |
| lastLogin | DateTime? | |

`admin_role`, `admin_role_label` and `permissions` are ignored, because admins are blocked from the app.

Derived values:
- `isVendor` = `roles.contains(VENDOR)`
- `isRider`
- `isAdmin`
- `initials`

## UserRole (enum)
`CUSTOMER | VENDOR | RIDER | ADMINISTRATOR`. An unknown value is parsed as `unknown`, which routes to sign-in with the generic error.

## ShopSummary
Built from `GET /api/vendor/shops` (`ShopSerializer`) or `me.shops` (`OwnShopBriefSerializer`).

| Field | Type | Notes |
|---|---|---|
| id | int | |
| name | String | |
| status | ShopStatus | `PENDING`, `APPROVED` or `REJECTED` |
| statusReason | String? | only from `vendor/shops` |
| businessType | BusinessType | `GOODS` or `SERVICES` |
| logoUrl | String? | |

## AuthSession (not serialized)
| Field | Storage | Notes |
|---|---|---|
| accessToken | memory only | replaced on every refresh |
| refreshToken | `TokenStore` (flutter_secure_storage key `mm_refresh_token`) | rewritten on every rotation and deleted on sign-out or failure |

## AuthState (sealed union, owned by AuthController)
```
unknown                          // splash, restoring
offlineRestore                   // token present but server unreachable → retry screen
unauthenticated(reason?)         // reason ∈ {none, sessionEnded, passwordReset, signedOut}
authenticated(user: UserProfile)
adminBlocked                     // admin signed in → website message, session wiped
```

### Transitions
| From | Event | To |
|---|---|---|
| unknown | no stored token | unauthenticated(none) |
| unknown | refresh + me OK | authenticated |
| unknown | network error | offlineRestore |
| unknown / offlineRestore | refresh 401 | unauthenticated(sessionEnded) |
| offlineRestore | retry OK | authenticated |
| unauthenticated | login/register OK, roles ∌ ADMINISTRATOR | authenticated |
| unauthenticated | login OK, roles ∋ ADMINISTRATOR | adminBlocked (server logout + wipe) |
| authenticated | refresh refused (401) | unauthenticated(sessionEnded) |
| authenticated | sign out | unauthenticated(signedOut) |
| authenticated | profile/avatar/verify updated | authenticated(updated user) |
| adminBlocked | "Back to sign in" | unauthenticated(none) |
| unauthenticated | password reset confirmed | unauthenticated(passwordReset), email prefilled |

## AppMode (in-memory, vendors only)
`seller | shopper`. The default is `seller` when `isVendor`. It is reset on each sign-in, and toggled from Account.

## ApiException
| Field | Type | Notes |
|---|---|---|
| kind | enum | `network`, `timeout`, `unauthorized`, `forbidden`, `validation`, `throttled`, `server`, `unknown` |
| statusCode | int? | |
| message | String | user-facing: the server `detail` or a mapped friendly text |
| fieldErrors | Map\<String, List\<String\>\> | from DRF field errors |

## Client-side validation rules (UX only; the server is authoritative)
- **email**: non-empty and a basic `x@y.z` shape.
- **password (sign-in)**: non-empty.
- **password (register/reset)**: at least 8 characters on the client. The server rules (similarity, common, numeric) produce field errors.
- **name**: trimmed, non-empty, at most 255 characters.
- **shop name**: trimmed, non-empty, at most 255 characters.
- **code**: exactly 6 digits.
- **phone**: optional; the server validates it.
