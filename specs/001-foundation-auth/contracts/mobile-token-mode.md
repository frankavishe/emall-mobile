# Contract: Backend mobile token mode (emall spec `009-mobile-token-auth`)

**Repo**: `C:\Users\User\Desktop\emall`, files `backend/apps/accounts/views.py` and `backend/tests/accounts/`.

**Goal**: let native clients receive and send the refresh token in JSON instead of a cookie. Web behavior must not change.

## Trigger
A request is in **mobile mode** when it has the header `X-Client: mobile`, compared case-insensitively. Nothing else changes the mode.

## Behavior

| Endpoint | Web (no header): unchanged | Mobile mode |
|---|---|---|
| `POST auth/login` | `{access, user}` + refresh cookie | `{access, refresh, user}`, **no cookie** |
| `POST auth/register/customer` | `{access, user}` + cookie | `{access, refresh, user}`, no cookie |
| `POST auth/register/vendor` | `{access, user, shops}` + cookie | `{access, refresh, user, shops}`, no cookie |
| `POST auth/refresh` | reads cookie → `{access}` + rotated cookie | reads body `{refresh}` → `{access, refresh}` (rotated), no cookie. A missing token returns `401 {"detail":"Refresh token missing."}` |
| `POST auth/logout` | blacklists cookie token, clears cookie → `204` | blacklists body `{refresh}` → `204`. An invalid or missing token still returns `204` |

Rotation and blacklist-after-rotation (`SIMPLE_JWT`) apply in both modes. A rotated-out token reused in mobile mode returns `401`.

## Implementation sketch (in `TokenResponseMixin`)
- `is_mobile_client(request)`: returns `request.headers.get("X-Client", "").lower() == "mobile"`.
- `attach_refresh(request, response, refresh)`:
  - in mobile mode: `response.data["refresh"] = refresh`
  - otherwise: `set_refresh_cookie(...)`
- `read_refresh(request)`:
  - in mobile mode: `request.data.get("refresh")`
  - otherwise: the cookie
- Replace the direct `set_refresh_cookie` / `get_refresh_token_from_cookie` calls in the register, login, refresh and logout views with these helpers. `clear_refresh_cookie` runs only for web.
- Set the response data before rendering. With DRF `Response`, `response.data` is mutable until it is rendered.

## Tests (`backend/tests/accounts/test_mobile_token_mode.py`)
1. Login in mobile mode returns `refresh` in the body and sets no `emall_refresh_token` cookie.
2. Customer and vendor registration in mobile mode return `refresh` in the body.
3. Refresh with a body token returns a new `access` and a *different* `refresh`. Reusing the old token returns `401`.
4. Refresh in mobile mode with no body returns `401`.
5. Logout in mobile mode blacklists the token, so a later refresh with it returns `401`.
6. Web regression: the existing `test_login.py`, `test_refresh.py` and `test_logout.py` pass unchanged.
7. A mobile header on refresh with only a cookie and no body returns `401`. Modes don't mix.

## Governance
Amend `emall/.specify/memory/constitution.md` Principle III to **v1.3.0** (MINOR):

> Native mobile clients identifying with `X-Client: mobile` MAY receive and send the refresh token in JSON bodies, and MUST store it only in OS-provided secure storage (Keychain/Keystore). Browser clients MUST continue to use the httpOnly cookie.

## Dev configuration (same spec)
- `backend/.env.example`: `ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2`.
- Document that, for device testing, `AWS_S3_CUSTOM_DOMAIN` must be a host the device can reach (e.g. `10.0.2.2:9000` for the emulator, or the LAN IP for a phone), so that `avatar_url` loads.
