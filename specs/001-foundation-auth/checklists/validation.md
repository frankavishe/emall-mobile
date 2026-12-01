# Validation: 001-foundation-auth (T077 / T078)

Scenarios are from `quickstart.md`. Mark each row **Pass**, **Fail** (with notes) or **Pending**.

**Environment:** emulator `Pixel_API35` (Android 15, emulator-5554); backend `emall` `feature/mobile-token-auth` @ `1c3b412` on Postgres (Docker); run on 2026-12-01.

## Automated checks

| Check | Result | Notes |
|---|---|---|
| `flutter analyze` | Pass | No issues (2026-12-01) |
| `flutter test` | Pass | Unit + widget tests, including `test/app/accessibility_test.dart` (light/dark, 1.3× text) |
| `integration_test/auth_flow_test.dart` | Pass | register → sign out → sign in → fresh ProviderScope restores via `auth/refresh` → home (19 s) |
| Static log audit (T077) | Pass | All logging goes through the dev-only `RedactingLogInterceptor`, which masks password/new_password/code/access/refresh/phone/msisdn, the Authorization/Cookie headers and multipart bodies. There are no other `print`/`debugPrint` calls in `lib/`. |

## Manual scenarios (emulator)

| # | Scenario | Result | Notes |
|---|---|---|---|
| V1 | Fresh install, launch → Splash then Sign in | Pending | |
| V2 | Customer / Vendor / Rider land in the right home | Pending | |
| V3 | Administrator → "Use the website"; relaunch shows Sign in | Pending | |
| V4 | Wrong password → "Invalid email or password." | Pending | |
| V5 | 1-min access token: silent refresh, exactly one `/auth/refresh` | Pending | |
| V6 | Force-close and relaunch → home directly | Pending | |
| V7 | Web password reset ends the device session | Pending | |
| V8 | Sign out online and in airplane mode; storage empty | Pending | |
| V9 | Register a customer; verify banner; OTP in the console | Pending | |
| V10 | Existing email / weak password → field errors | Pending | |
| V11 | Register a vendor (Services) → Pending approval, locked tools | Pending | |
| V12 | Approve in web admin → "Approved" within 5 s of resume | Pending | |
| V13 | Reject with a reason → "Rejected" plus the reason | Pending | |
| V14 | Verify email: success / wrong code / 60 s resend | Pending | |
| V15 | Forgot password: identical message; reset works | Pending | |
| V16 | Edit profile and avatar (gallery, camera, remove) persist | Pending | |
| V17 | Airplane mode → offline banner, Retry, recovery | Pending | |
| V18 | Six rapid failed logins → "Too many attempts…" | Pending | Widget-tested on every auth form (T075) |
| V19 | Vendor mode switch Shop ↔ Seller | Pending | |
| V20 | `adb logcat` during V1–V16 shows no passwords, codes or tokens | Partial pass | Logcat during the integration flow (register, login, refresh, me, logout; 3,161 lines): 0 JWTs, 0 Bearer values, test password absent; access/refresh/password/phone logged as `***`. Verify/reset code and avatar flows not yet exercised on device (redaction of `code` is covered by `test/core/redaction_test.dart`). |
| V21 | Backgrounding mid-form keeps the typed text | Pending | |

## Success criteria

| Criterion | Target | Measured | Result |
|---|---|---|---|
| SC-001 cold start to home (V6, `flutter run --profile`) | ≤ 3 s | | Pending |
| SC-003 1-hour session with `ACCESS_TOKEN_LIFETIME_MINUTES=1` | 0 unexpected sign-outs | | Pending |

Useful command for V20:

```sh
adb logcat -c && adb logcat | grep -iE "password|\"code\"|access|refresh|bearer"
```
