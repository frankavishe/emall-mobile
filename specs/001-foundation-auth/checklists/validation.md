# Validation: 001-foundation-auth (T077 / T078)

Scenarios are from `quickstart.md`. Mark each row **Pass**, **Fail** (with notes) or **Pending**.

**Environment:** emulator `Pixel_API35` (Android 15, emulator-5554); backend `emall` `feature/mobile-token-auth` @ `1c3b412` on Postgres (Docker); run on 2026-12-01. Manual scenarios used a `--profile --dart-define=ENV=dev` build, driven through `adb`.

## Automated checks

| Check | Result | Notes |
|---|---|---|
| `flutter analyze` | Pass | No issues (2026-12-01) |
| `flutter test` | Pass | 198 unit and widget tests, including `test/app/accessibility_test.dart` (light/dark, 1.3× text) |
| `integration_test/auth_flow_test.dart` | Pass | register → sign out → sign in → fresh ProviderScope restores via `auth/refresh` → home (19 s) |
| `integration_test/auth_scenarios_test.dart` | Pass | 9/9 tests, none skipped, run with the seeded admin and rider (3 min 48 s). Covers V1–V4, V8–V15, V18 and V19. |
| `integration_test/session_soak_test.dart` | Partial | Run 2026-12-14 against a second backend on :8001 with `ACCESS_TOKEN_LIFETIME_MINUTES=1` (verified `0:01:00`). Stopped by the user after 1 check: 1 `POST /api/auth/refresh` → 200, 0 sign-outs. The full 60-min run is still to do. |
| Static log audit (T077) | Pass | All logging goes through the dev-only `RedactingLogInterceptor`, which masks password/new_password/code/access/refresh/phone/msisdn, the Authorization/Cookie headers and multipart bodies. There are no other `print`/`debugPrint` calls in `lib/`. |

## Manual scenarios (emulator)

| # | Scenario | Result | Notes |
|---|---|---|---|
| V1 | Fresh install, launch → Splash then Sign in | Pass | `auth_scenarios_test` V1/V8 |
| V2 | Customer / Vendor / Rider land in the right home | Pass | Rider → Deliveries (scenarios test). Vendor → Seller home with shop status (V11). Customer → Shop tabs (device). |
| V3 | Administrator → "Use the website"; relaunch shows Sign in | Pass | Scenarios test V2/V3 |
| V4 | Wrong password → "Invalid email or password." | Pass | Scenarios test |
| V5 | 1-min access token: silent refresh, exactly one `/auth/refresh` | Pass (partial: 1 cycle) | Soak run: after 70 s the access token had expired; the resume made exactly one `/auth/refresh` (200) and stayed on Home. Only one cycle was observed before the run was stopped. |
| V6 | Force-close and relaunch → home directly | Pass | `am force-stop` + relaunch lands on Home via `auth/refresh` + `auth/me` (3 runs). Timing is under SC-001. |
| V7 | Web password reset ends the device session | Pass | Reset confirmed through `auth/password-reset/confirm`; the next device refresh got 401 "Token is blacklisted" → Sign in with "Your session has ended. Please sign in again." |
| V8 | Sign out online and in airplane mode; storage empty | Pass | Online: scenarios test (storage checked empty). Airplane mode: sign-out went straight to Sign in; the online relaunch made 0 requests and showed Sign in, so no token was left. |
| V9 | Register a customer; verify banner; OTP in the console | Pass | Scenarios test V9/V14 plus device. The OTP arrives by email because the dev `.env` uses SMTP; set `EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend` to print it. |
| V10 | Existing email / weak password → field errors | Pass | Scenarios test |
| V11 | Register a vendor (Services) → Pending approval, locked tools | Pass | Scenarios test: 3 locked tools |
| V12 | Approve in web admin → "Approved" within 5 s of resume | Pass | Scenarios test: admin API approve, then resume |
| V13 | Reject with a reason → "Rejected" plus the reason | Pass | Scenarios test |
| V14 | Verify email: success / wrong code / 60 s resend | Pass | Wrong code and resend countdown: scenarios test. Success on device: code accepted, banner gone, Account shows "Verified". |
| V15 | Forgot password: identical message; reset works | Pass | Identical message and wrong-code error: scenarios test. A correct-code reset (done through the API, not the app form) followed by sign-in with the new password on the device worked. |
| V16 | Edit profile and avatar (gallery, camera, remove) persist | Pass | Name and phone saved. Avatar from the gallery (Photo Picker) and from the emulator camera, then removed (initials shown). Name, phone and avatar persisted across sign-out/in. **Dev note:** the backend returns MinIO URLs on `http://localhost:9000/…`, which the emulator can't reach, so the app shows initials until `adb reverse tcp:9000 tcp:9000` (or a LAN-reachable media URL) is set. |
| V17 | Airplane mode → offline banner, Retry, recovery | Pass | Resume offline: "You're offline" banner, session kept. Offline cold start: splash with "You're offline" and Retry; Retry after reconnecting → Home. |
| V18 | Six rapid failed logins → "Too many attempts…" | Pass | Scenarios test (also widget-tested on every auth form, T075) |
| V19 | Vendor mode switch Shop ↔ Seller | Pass | Scenarios test |
| V20 | `adb logcat` during V1–V16 shows no passwords, codes or tokens | Pass | Profile build on device (22,737 lines, 33 requests covering login, refresh, me, PATCH me, avatar PUT/DELETE, verify confirm, logout): 0 JWTs, 0 Bearer values, 0 passwords (old and new), the real verify code absent, the phone number absent; fields logged as `***`. Scenarios run (37 requests; under `flutter test` the logs go to the runner output, which was audited too): 0 hits for JWTs, passwords or the wrong codes `914273`/`582614`. |
| V21 | Backgrounding mid-form keeps the typed text | Pass | Typed name, email and password, then HOME → Settings → back (same process): all three fields kept, password included |

## Success criteria

| Criterion | Target | Measured | Result |
|---|---|---|---|
| SC-001 cold start to home (V6, `--profile`) | ≤ 3 s | 12.0 / 13.3 / 13.4 s on the emulator (median 13.3 s); network part (`refresh` + `me`) ≈ 1.3 s | **Open: needs a physical device.** The emulator is too slow for a valid reading: the stock Settings app takes 4.7–7.5 s to cold start on it (normally < 1 s). The app does nothing before `runApp`, and the time goes to process start → Dart VM (3–6 s) and VM → first frame (~8 s). Re-measure on a mid-range Android phone. |
| SC-003 1-hour session with `ACCESS_TOKEN_LIFETIME_MINUTES=1` | 0 unexpected sign-outs | 1 check (~75 s) before the run was stopped; 0 sign-outs | **Pending**: re-run `session_soak_test.dart` for the full 60 min. |

## Follow-ups found during validation

- **SC-001:** measure on a physical device (see above).
- **SC-003:** finish the 60-minute soak (`integration_test/session_soak_test.dart`, see its header for the commands).
- **Branding (phase 008):** the Android 12+ system splash and the launcher icon are still the default Flutter logo. Add `flutter_launcher_icons` / `flutter_native_splash` with MangiMall assets.
- **Backend dev config:** media URLs use `localhost:9000`, so avatars don't load on emulators or phones without `adb reverse`. Consider a device-reachable public media URL for the dev profile.

Useful command for V20:

```sh
adb logcat -c && adb logcat | grep -iE "password|\"code\"|access|refresh|bearer"
```
