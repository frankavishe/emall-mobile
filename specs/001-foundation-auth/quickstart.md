# Quickstart & Validation: Foundation & Authentication

## Prerequisites
- Flutter 3.44+ (`flutter doctor` is clean for Android).
- An Android emulator (API 23+), or a phone on the same LAN.
- The emall backend running locally with spec 009 (mobile token mode) merged. See [contracts/mobile-token-mode.md](./contracts/mobile-token-mode.md).

## 1. Run the backend for devices
In `C:\Users\User\Desktop\emall`:

1. Start Postgres and MinIO:
   ```
   docker compose up -d
   ```
2. In `backend/.env`, set:
   ```
   ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2
   EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend   # OTP codes print in the terminal
   AWS_S3_CUSTOM_DOMAIN=10.0.2.2:9000/<bucket>                   # so avatar URLs load in the emulator
   ```
3. Run the backend:
   ```
   cd backend
   python manage.py migrate
   python manage.py runserver 0.0.0.0:8000
   ```
4. Check mobile mode is on. The response should include `"refresh"` in the body and no `Set-Cookie: emall_refresh_token`:
   ```
   curl -s -X POST http://localhost:8000/api/auth/login -H "X-Client: mobile" -H "Content-Type: application/json" -d '{"email":"<user>","password":"<pw>"}'
   ```

Test accounts: create one Customer, one Vendor, one Rider (created by an admin) and one Administrator, using the existing seed/admin tooling or the web app.

## 2. Run the app
```
flutter pub get
dart run build_runner build -d
flutter run --dart-define=ENV=dev
# physical phone: flutter run --dart-define=ENV=dev --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/
```

## 3. Automated checks
```
flutter analyze            # must report: No issues found
flutter test               # unit + widget tests
flutter test integration_test/auth_flow_test.dart   # needs emulator + local backend
```
Backend:
```
cd ..\emall\backend
pytest tests/accounts
```

## 4. Manual validation scenarios
| # | Scenario | Expected | Spec |
|---|---|---|---|
| V1 | Fresh install, launch | Splash then Sign in | US1-1 |
| V2 | Sign in as Customer / Vendor / Rider | Shop tabs / Seller home with shop status / Rider home | US1-2..4, SC-004 |
| V3 | Sign in as Administrator | "Use the website" screen; relaunch shows Sign in | US1-5, FR-011 |
| V4 | Wrong password | "Invalid email or password." | US1-6 |
| V5 | Set backend `ACCESS_TOKEN_LIFETIME_MINUTES=1`, wait 70 s, open Account / pull to refresh | Works with no re-prompt; backend log shows exactly **one** `/auth/refresh` | US2-1/2 |
| V6 | Force-close and relaunch | Lands in home directly | US2-3, SC-001 |
| V7 | Sign in on the device, then reset the password from the web | The next refresh on the device shows "Your session has ended…" and Sign in | US2-4, US6-5 |
| V8 | Sign out, then airplane-mode sign-out | Both sign out locally; secure storage is empty | US2-5/6, SC-005 |
| V9 | Register a customer | Signed in; verify banner; OTP printed in the backend console | US3-1 |
| V10 | Register with an existing email / weak password | Errors on the matching fields | US3-2/3 |
| V11 | Register a vendor (Services type) | Seller home shows "Pending approval" and locked tools | US4-1/3 |
| V12 | Approve the shop in web admin, return to the app | Shows "Approved" within 5 s of resume | US4-4, SC-009 |
| V13 | Reject with a reason | "Rejected" plus the reason | US4-5 |
| V14 | Verify the email with the console code; wrong code; resend | Success and banner gone / generic error / 60 s countdown | US5 |
| V15 | Forgot password with an unknown email and a known email | Identical message; reset with the code works | US6 |
| V16 | Edit name and phone, set an avatar from the gallery and the camera, remove it | Persists across sign-out/in | US7 |
| V17 | Airplane mode on any data screen | Offline banner, error state with Retry, recovers when back online | FR-004/005, SC-007 |
| V18 | Six rapid failed logins | Friendly "Too many attempts…" message | FR-036 |
| V19 | Vendor: Account → Switch to shopping → back | Moves between the Shop tabs and the Seller home | navigation.md |
| V20 | `adb logcat` during V1–V16 | No passwords, codes or tokens appear | SC-006 |
| V21 | Type in the registration form, switch to another app, return | The typed text is still there (password included while the app process lives) | Edge case "App backgrounded mid-form" |
