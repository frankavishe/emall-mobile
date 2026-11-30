# Feature Specification: Foundation & Authentication

**Feature Branch**: `001-foundation-auth`

**Created**: 2026-11-30

**Status**: Draft

**Input**: User description: "Phase 001 — Foundation & Authentication. Phase 001 of the MangiMall mobile app delivers the app foundation plus account and authentication flows for Customer, Vendor and Rider users, backed by the existing backend auth API. Stories: launch and sign in; stay signed in securely; register as customer; register as vendor; verify email with a 6-digit code; reset a forgotten password; view and edit profile. Cross-cutting: branding with light/dark modes, dev/staging/prod environments, loading/empty/error states, offline indicator, no rider self-registration, no sensitive values in logs. Dependency: backend mobile token mode (emall spec 009-mobile-token-auth). Out of scope: catalog, cart, orders, vendor shop management beyond status, rider deliveries, push notifications, admin."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Launch and sign in (Priority: P1)

A MangiMall user (Customer, Vendor or Rider) opens the app and sees a branded splash screen. If they have no active session, the app shows the sign-in screen. They enter their email and password and arrive at the home area for their role:

- **Customer:** a shell with Home, Categories, Cart, Orders and Account tabs. The content of everything except Account is a placeholder in this phase.
- **Vendor:** a vendor home showing their shop status.
- **Rider:** a rider home.

An Administrator who signs in is told that administration happens on the MangiMall website and is not signed in to the app.

**Why this priority**: every other feature of the app depends on knowing who the user is. Without sign-in, nothing else can be delivered.

**Independent Test**: use existing Customer, Vendor and Rider accounts (created on the web or by an admin), plus one Administrator account. Sign in with each one. Each user should land in the correct area, and the Administrator should see the "use the website" message.

**Acceptance Scenarios**:

1. **Given** the app is opened with no saved session, **When** the splash finishes, **Then** the sign-in screen is shown.
2. **Given** a registered Customer on the sign-in screen, **When** they enter the correct email and password, **Then** they land on the Customer home tabs.
3. **Given** a registered Vendor, **When** they sign in, **Then** they land on the Vendor home, which shows each of their shops with its approval status.
4. **Given** a Rider account created by an administrator, **When** the rider signs in, **Then** they land on the Rider home.
5. **Given** an Administrator account, **When** it signs in, **Then** the app shows "Administration is available on the MangiMall website" and keeps no session on the device.
6. **Given** a wrong email or wrong password, **When** the user submits, **Then** one generic message ("Invalid email or password.") is shown. The message does not reveal which field was wrong.
7. **Given** the sign-in form, **When** the email is malformed or a field is empty, **Then** submission is blocked with an inline message on that field.

---

### User Story 2 - Stay signed in securely (Priority: P1)

A signed-in user keeps using the app without being asked to sign in again every few minutes. Short-lived access is renewed silently in the background.

- When the user closes and reopens the app within 7 days of their last renewal, they go straight to their home area.
- When the session can no longer be renewed (it expired, the password was reset, or the user signed out elsewhere), the user is returned to the sign-in screen with a clear explanation.
- Signing out ends the session both on the server and on the device.

**Why this priority**: without persistent, secure sessions the app is unusable on a phone. It also protects users' accounts if a device is lost.

**Independent Test**: sign in, then wait past the short access lifetime (or simulate it) and keep using the app. No re-prompt should appear. Then force-close and reopen the app; the user should still be signed in. Then sign out, reopen the app, and confirm the sign-in screen is shown and the old session is rejected by the server.

**Acceptance Scenarios**:

1. **Given** a signed-in user whose short-lived access has expired, **When** they perform any action, **Then** the action completes without asking them to sign in again.
2. **Given** several actions happen at the same moment while access is expired, **When** renewal happens, **Then** exactly one renewal takes place and every action completes.
3. **Given** a signed-in user, **When** they force-close and reopen the app within 7 days, **Then** they land directly in their home area.
4. **Given** a session that can no longer be renewed, **When** the app tries to renew, **Then** the user sees "Your session has ended. Please sign in again." and lands on the sign-in screen with all session data removed from the device.
5. **Given** a signed-in user, **When** they tap Sign out and confirm, **Then** the session is ended on the server, all session data is removed from the device, and the sign-in screen is shown.
6. **Given** sign-out is attempted while offline, **When** the server cannot be reached, **Then** the device's session data is still removed and the user is signed out locally.

---

### User Story 3 - Register as a customer (Priority: P2)

A new shopper creates a MangiMall account with their name, email and password.

- Problems with the input (weak password, email already in use, invalid email) are shown next to the relevant field.
- On success the user is signed in immediately and lands on the Customer home.
- A banner reminds them to verify their email, with a shortcut to the verification screen.

**Why this priority**: new customer acquisition matters, but existing users (Story 1) can already get value without it.

**Independent Test**: register with a new email. The user should be signed in on the Customer home with a "verify your email" prompt, and a verification code should be sent to that email.

**Acceptance Scenarios**:

1. **Given** the registration screen, **When** a valid name, unused email and strong password are submitted, **Then** the account is created, the user is signed in on the Customer home, and a "verify your email" prompt is visible.
2. **Given** an email that is already registered, **When** the user submits, **Then** an error appears on the email field and no account is created.
3. **Given** a password that fails the strength rules, **When** the user submits, **Then** the server's reasons appear on the password field.
4. **Given** the registration screen, **When** the user looks for account types, **Then** only Customer and Vendor registration are offered. Rider registration is never offered.

---

### User Story 4 - Register as a vendor (Priority: P2)

A seller creates a Vendor account with their name, email, password and the name of their first shop. They are signed in and land on the Vendor home, which clearly shows the shop as **Pending approval**.

- Vendor tools are shown as locked until an administrator approves the shop, with an explanation of why.
- When the shop is approved or rejected, the new status is shown the next time the app returns to the foreground or the user pulls to refresh.
- A rejected shop also shows the reason, when one was given.

**Why this priority**: vendors are the supply side of the marketplace. The vendor tools themselves arrive in Phase 006, so in this phase only registration and status visibility are delivered.

**Independent Test**: register a vendor with a new shop name and confirm "Pending approval" is shown. Have an admin approve the shop on the web, then bring the app back to the foreground; the status should read "Approved".

**Acceptance Scenarios**:

1. **Given** the vendor registration screen, **When** valid details and an unused shop name are submitted, **Then** the vendor is signed in and the Vendor home shows the shop as "Pending approval".
2. **Given** a shop name that is already taken, **When** the user submits, **Then** an error appears on the shop name field.
3. **Given** a vendor whose shop is pending, **When** they view the Vendor home, **Then** vendor tools are locked with the explanation "Your shop is awaiting approval by MangiMall."
4. **Given** an admin has approved the shop since the app was last opened, **When** the app returns to the foreground or the user pulls to refresh, **Then** the status shows "Approved".
5. **Given** an admin rejected the shop with a reason, **When** the vendor views the Vendor home, **Then** the status shows "Rejected" together with the reason.

---

### User Story 5 - Verify email with a 6-digit code (Priority: P2)

A user whose email is not yet verified opens the verification screen (from the banner or their profile) and enters the 6-digit code they received by email. They can request a new code if it did not arrive or has expired. Once verified, the reminder banner disappears.

**Why this priority**: verification builds trust and is needed for later flows, but it does not block a user from signing in.

**Independent Test**: register, read the code from the email (in development, from the backend console), and enter it. The account should show as verified and the banner should disappear.

**Acceptance Scenarios**:

1. **Given** an unverified user with a valid code, **When** they enter it, **Then** the app shows "Email verified" and the reminder banner disappears.
2. **Given** a wrong, expired or used code, **When** it is entered, **Then** "This code is invalid or has expired." is shown.
3. **Given** the verification screen, **When** the user taps Resend code, **Then** a new code is sent, any earlier code stops working, and Resend is disabled for 60 seconds with a countdown.
4. **Given** an already verified account, **When** a code is submitted, **Then** "Email already verified" is shown as a success, not an error.
5. **Given** too many attempts in a short time, **When** the server refuses further attempts, **Then** the user is told to wait and try again later.

---

### User Story 6 - Reset a forgotten password (Priority: P3)

A user who forgot their password taps "Forgot password?" on the sign-in screen and enters their email. The app always shows the same confirmation, whether or not the email is registered. The user then enters the 6-digit code from the email and a new password. On success, every existing session for that account ends (including on other devices), and the user is returned to sign in with the new password.

**Why this priority**: important for account recovery, but it is used rarely.

**Independent Test**: request a reset for a registered email and for an unregistered email; both should show identical messages. Complete the reset with the code; the old password should stop working, the new one should work, and any other signed-in device should be signed out.

**Acceptance Scenarios**:

1. **Given** any email address, **When** a reset is requested, **Then** the app shows "If that email is registered, a reset code has been sent." and moves to the code entry step.
2. **Given** a valid code and a strong new password, **When** the user submits, **Then** "Password updated. Please sign in again." is shown and the sign-in screen opens with the email pre-filled.
3. **Given** a wrong or expired code, **When** the user submits, **Then** "This code is invalid or has expired." is shown.
4. **Given** a weak new password, **When** the user submits, **Then** the strength reasons appear on the password field.
5. **Given** the user was signed in on another device, **When** the reset completes, **Then** that device's session ends the next time it tries to renew (Story 2, scenario 4).

---

### User Story 7 - View and edit profile (Priority: P3)

A signed-in user opens their Account area and sees:

- their name, email, role, email verification status and profile photo;
- for Vendors, each of their shops with its approval status.

They can change their display name and set a profile photo (taken with the camera or chosen from the gallery) or remove it. Sign out is also available here.

**Why this priority**: useful and expected, but not on the critical path for the first release of this phase.

**Independent Test**: open the Account area and check that the shown details match the account. Change the name and photo, then sign out and back in; the changes should persist.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they open Account, **Then** their name, email, role, verification status and photo (or initials placeholder) are shown.
2. **Given** a Vendor, **When** they open Account, **Then** each shop is listed with its status.
3. **Given** the edit profile screen, **When** the user saves a new non-empty name, **Then** the new name is shown everywhere in the app.
4. **Given** the user chooses a photo from the camera or gallery, **When** it uploads, **Then** the new photo is shown. If the upload fails, the previous photo remains and an error with retry is shown.
5. **Given** a user with a photo, **When** they remove it, **Then** the initials placeholder is shown.
6. **Given** the app has no camera or photo permission, **When** the user tries to pick a photo, **Then** the app explains why the permission is needed and offers to open the device settings.

---

### Edge Cases

- **No network at launch with a saved session:** the user is not signed out just because they are offline. The app shows its offline state and retries renewal when the connection returns.
- **Slow or flaky network:** every request has a visible loading state and a time limit. Failed screens show an error with a Retry action. A double tap cannot submit a form twice.
- **Server rate limiting** (too many sign-in, registration or code attempts): a friendly "Too many attempts, please wait and try again" message is shown, never a raw error.
- **Session renewed on another device:** when the server rejects renewal on this device, the user is cleanly signed out (Story 2, scenario 4).
- **User role changes or account deactivated:** on next renewal or profile load, the app signs the user out or routes them by their current server-reported role.
- **Vendor with multiple shops:** every shop is listed with its own status. Vendor tools unlock only when at least one shop is approved.
- **App backgrounded mid-form:** text the user has typed is kept when they return within the same app session. Passwords are never kept after the app is closed.
- **Unexpected server error:** the user sees a generic "Something went wrong" message with Retry. No technical details or sensitive values are shown.
- **Device dark mode:** all screens follow the device's light or dark setting.
- **Blocked account:** when an administrator has blocked the account, sign-in shows the server's "This account has been blocked. Contact support." message instead of the generic one.

## Clarifications

### Session 2026-11-30 (planning)

- Q: How are vendors represented by the server? → A: A vendor is a customer account that can also sell (roles = Customer + Vendor). Vendors land in Seller mode and can switch to Shop mode (FR-010).
- Q: What does vendor registration need beyond a shop name? → A: A business type (Goods or Services). An existing customer can upgrade by registering with the same email and password (FR-019).
- Q: Which profile fields are editable? → A: Name, an optional phone number, and the avatar (FR-033/034).

## Requirements *(mandatory)*

### Functional Requirements

**Foundation**

- **FR-001**: The app MUST show a MangiMall-branded splash screen on launch while it checks for a saved session, for no longer than needed to decide where to go.
- **FR-002**: The app MUST support three environments (development, staging, production), each pointing at its own MangiMall server, chosen when the app is built rather than by the user.
- **FR-003**: The app MUST apply MangiMall branding (logo, navy and teal colours, rounded controls) and support both light and dark appearance, following the device setting.
- **FR-004**: Every screen that loads data MUST show distinct loading, empty (where applicable) and error-with-retry states.
- **FR-005**: The app MUST show a visible indicator when the device is offline and recover automatically when connectivity returns.
- **FR-006**: The app MUST NEVER display or record passwords, verification or reset codes, or session credentials in logs, crash reports or analytics.
- **FR-007**: The app MUST translate server validation errors into messages on the relevant form fields, and general errors into a single readable message.

**Sign-in and session**

- **FR-008**: Users MUST be able to sign in with email and password.
- **FR-009**: A failed sign-in MUST show one generic message that does not reveal whether the email or the password was wrong.
- **FR-010**: After sign-in, the app MUST route the user by their server-reported roles: Customer home tabs, Vendor (Seller) home or Rider home. Every vendor account is also a shopper, so vendors MUST be able to switch between Seller mode and Shop mode from Account.
- **FR-011**: Administrator accounts MUST NOT be signed in to the app. They MUST see a message directing them to the website, and no session data may be kept.
- **FR-012**: The app MUST renew short-lived access silently. Concurrent requests that find access expired MUST cause exactly one renewal.
- **FR-013**: The app MUST keep the user signed in across restarts for as long as the server allows renewal (up to 7 days of inactivity).
- **FR-014**: Session credentials MUST be stored only in the device's secure, encrypted credential storage. Short-lived access MUST be held only in memory.
- **FR-015**: When renewal is refused, the app MUST erase all session data from the device, return to sign-in, and explain that the session ended.
- **FR-016**: Signing out MUST end the session on the server (when reachable) and always erase all session data from the device.
- **FR-017**: Role-based routing and locked areas in the app are conveniences only. The app MUST still handle "not allowed" responses from the server gracefully on any screen.

**Registration**

- **FR-018**: New users MUST be able to register as a Customer with name, email and password.
- **FR-019**: New users MUST be able to register as a Vendor with name, email, password, a first shop name and a business type (Goods or Services). An existing customer who registers as a vendor with the same email and correct password MUST have the shop added to their existing account, and MUST be told so.
- **FR-020**: The app MUST NOT offer Rider or Administrator registration.
- **FR-021**: After registering, the user MUST be signed in immediately and routed to their role's area.
- **FR-022**: Duplicate email, duplicate shop name and weak password errors MUST be shown on the matching field.

**Email verification**

- **FR-023**: Unverified users MUST see a verification reminder with a shortcut to verification. The reminder appears on every launch until the email is verified, and the user may hide it for the current app session.
- **FR-024**: Users MUST be able to enter a 6-digit code to verify their email, and to request a new code at most once every 60 seconds.
- **FR-025**: An invalid, expired or used code MUST produce one generic message. "Already verified" MUST be shown as success.

**Password reset**

- **FR-026**: Users MUST be able to request a password reset by email from the sign-in screen. The confirmation MUST be identical whether or not the email is registered.
- **FR-027**: Users MUST be able to complete the reset by entering the 6-digit code and a new password.
- **FR-028**: After a successful reset, the user MUST be returned to sign-in with their email pre-filled.

**Vendor shop status**

- **FR-029**: The Vendor home MUST list each of the vendor's shops with its status (Pending approval, Approved or Rejected, plus the rejection reason if given).
- **FR-030**: Vendor tools MUST appear locked, with an explanation, until at least one shop is Approved. The tools themselves are delivered in a later phase.
- **FR-031**: Shop status MUST refresh when the app returns to the foreground and on pull-to-refresh.

**Profile**

- **FR-032**: Users MUST be able to view their name, email, role, verification status, profile photo and (for Vendors) shops.
- **FR-033**: Users MUST be able to change their display name and optional phone number. An empty name MUST be rejected.
- **FR-034**: Users MUST be able to set a profile photo from the camera or gallery, and remove it.
- **FR-035**: When camera or photo permission is denied, the app MUST explain why it is needed and offer a way to the device settings.

**Rate limiting and errors**

- **FR-036**: When the server reports too many attempts, the app MUST show a friendly wait-and-retry message.

### Key Entities

- **User account**: the person signed in. Name, email, role (Customer, Vendor, Rider or Administrator), email verification status and optional profile photo.
- **Session**: the user's signed-in state on this device. Short-lived access plus a longer-lived renewal credential that changes on every renewal. It ends on sign-out, on a password reset, or when the server refuses renewal.
- **Vendor home / Seller mode**: the same thing. "Vendor home" is the home screen of the app's Seller mode, and "Shop mode" is the customer tabs.
- **Shop (summary)**: a vendor's shop as shown in this phase. Name, approval status (Pending, Approved or Rejected) and optional rejection reason.
- **Verification / reset code**: a 6-digit, single-use, 10-minute code sent by email. It dies on use, on expiry or after 5 wrong attempts.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A returning user with a valid session reaches their home area within 3 seconds of tapping the app icon on a mid-range Android phone over 4G.
- **SC-002**: A new customer completes registration in under 2 minutes.
- **SC-003**: Over a continuous 1-hour usage test, users are never asked to sign in again while their session remains valid (zero unexpected sign-outs).
- **SC-004**: 100% of sign-ins route the user to the correct area for their role (tested with all four roles).
- **SC-005**: After sign-out or a password reset, 0 session credentials remain on the device, and the old session is rejected by the server.
- **SC-006**: A review of logs and crash output from a full test pass contains 0 occurrences of passwords, codes or session credentials.
- **SC-007**: Every data-loading screen shows a loading state, and a recoverable error state with a working Retry, when tested with the network turned off.
- **SC-008**: 90% of test users complete sign-in, registration and email verification on their first attempt without help.
- **SC-009**: A vendor sees an admin's approval decision within 5 seconds of returning the app to the foreground.

## Assumptions

- **Backend API:** the existing MangiMall backend authentication service (registration, sign-in, renewal, sign-out, profile, avatar, email verification, password reset) is reused as-is. Its documented behaviour (generic error messages, 6-digit codes valid 10 minutes, renewal rotation, the password-strength rules) is authoritative.
- **Backend change (dependency):** the backend must support a mobile session mode in which the renewal credential is handed to the app rather than kept in a browser cookie. This is delivered as backend spec `emall/specs/009-mobile-token-auth`, along with an amendment to the backend constitution (v1.3.0) and development server settings that let emulators and devices reach the API and images.
- **Vendor shop list:** the vendor shop list with status and rejection reason is available from the user's profile and the vendor shop list. No new backend endpoint is needed for this phase.
- **Accounts by admins:** Rider and Administrator accounts are created by administrators on the web.
- **Language:** English only in this phase. Swahili localisation is a later phase.
- **Platforms:** Android is the primary target. iOS is supported from the same codebase, but App Store release preparation happens in Phase 008.
- **Resend timer:** the 60-second resend cooldown is a client-side courtesy. The server's own throttling remains authoritative.
- **Out of scope:**
  - catalog browsing, cart, checkout, orders and bookings (Phases 002–005);
  - vendor shop management tools (Phase 006);
  - rider deliveries (Phase 007);
  - push notifications (Phase 008);
  - any administrator features.
