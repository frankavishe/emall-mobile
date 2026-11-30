<!--
Sync Impact Report
- Version change: [TEMPLATE] → 1.0.0 (initial ratification)
- Principles defined: I. Server Is the Authority; II. Secure Token & Data Handling (NON-NEGOTIABLE);
  III. Contract Fidelity; IV. Feature-First Clean Architecture; V. Spec-Driven, Staged Delivery;
  VI. Tanzania-First, Real-World Mobile UX
- Added sections: Quality Gates & Non-Functional Requirements; Development Workflow; Governance
- Removed sections: none
- Deferred TODOs: none
- Templates requiring follow-up: none (plan/spec/tasks templates reference the constitution
  generically)
- Cross-repo dependency: Principle II relies on the backend's opt-in mobile token mode, which
  requires an amendment of the backend constitution (emall v1.2.0 → v1.3.0, Principle III)
-->

# MangiMall Mobile Constitution

MangiMall Mobile is the Flutter client (Android and iOS) for the existing MangiMall / eMall Django
REST backend (`C:\Users\User\Desktop\emall`). One app serves the Customer, Vendor and Rider roles.
Administrators keep using the web app. The backend's own constitution
(`emall/.specify/memory/constitution.md`) still governs all server-side behavior. This document
governs only the mobile client.

## Core Principles

### I. Server Is the Authority
The server enforces every role, permission and business rule. That includes the four-role model,
the Administrator tiers and the Vendor shop approval gate (PENDING / APPROVED / REJECTED).
- Client route guards, role-based shells and hidden UI exist for UX only. Nothing may rely on
  them for authorization.
- The app MUST react correctly to `401`/`403` responses and to the server-reported shop status. It
  MUST NOT bypass or "optimistically" assume a permission.
- Rider accounts MUST NOT be self-registered from the app. Only Customer and Vendor registration
  are offered.

Rationale: a mobile binary can be decompiled and tampered with, so any client-side check can be
defeated.

### II. Secure Token & Data Handling (NON-NEGOTIABLE)
**Tokens**
- The access token MUST live only in memory.
- The refresh token MUST be stored only in `flutter_secure_storage` (iOS Keychain / Android
  Keystore). Never use SharedPreferences, plain files or logs.
- The refresh token is obtained via the backend's opt-in mobile token mode (`X-Client: mobile`).
- Token refresh MUST be single-flight: concurrent `401`s trigger exactly one refresh, because the
  backend rotates and blacklists refresh tokens.
- Logout MUST blacklist the token server-side and wipe secure storage.

**Sensitive data**
- The app MUST NEVER log, print or send to analytics any token, password, OTP, MSISDN or payment
  reference.
- The app MUST NEVER collect or store raw card numbers or CVV.

**Transport and secrets**
- All non-dev builds MUST use HTTPS/WSS.
- Secrets MUST NOT be committed. Build-time configuration comes from `--dart-define`.

Rationale: the backend's "secure access to consumer's confidential data" requirement extends to
every device the app runs on.

### III. Contract Fidelity
Data models and API calls MUST mirror the backend's documented contracts in
`emall/specs/*/contracts/*.md` and its actual serializers. That covers paths (no trailing slash),
field names, enums, pagination (`?page=`, 20 per page) and error shapes.
- The client MUST NOT invent endpoints or rely on undocumented behavior.
- When the app needs something the backend lacks (e.g. the mobile token mode, push device
  tokens, wishlist), that gap MUST be recorded as an explicit backend spec or task in the emall
  repo. It MUST NOT be faked or worked around in the client.

Rationale: two repos only stay coherent if the API contract is the single source of truth.

### IV. Feature-First Clean Architecture
The codebase MUST be organized as:
- `lib/core/` for network, storage, errors, theme, routing primitives and utilities.
- `lib/features/<feature>/{data,domain,presentation}` for each feature.
- `lib/app/` for app bootstrap, the router and the role shells.

Standard libraries:
- State management: Riverpod with code generation.
- Navigation: go_router, with role-based shell routes.
- HTTP: dio, with one shared client and interceptors.
- Immutable models and JSON: freezed / json_serializable.

Rules:
- Widgets MUST NOT call dio directly. Data flows widget → provider/notifier → repository →
  API client.
- Beyond this structure, prefer the simplest implementation (YAGNI). No speculative abstraction
  layers.

Rationale: one predictable structure lets each phase add a feature folder without reshaping the
app.

### V. Spec-Driven, Staged Delivery
Every phase MUST move through Spec Kit in order: specify → (clarify) → plan → tasks → (analyze)
→ implement. Each artifact is reviewed before the next stage begins.
- Implementation MUST proceed in reviewable chunks, such as one user story or task group at a
  time.
- A chunk is done only when it has been run for real on an emulator or device against the local
  backend.
- Large, unreviewed, all-at-once generation is prohibited.

Rationale: the project is built phase by phase as a deliberate, reviewable process, matching the
backend's workflow.

### VI. Tanzania-First, Real-World Mobile UX
**Locale and payments**
- Money MUST be displayed as whole Tanzanian shillings (`TZS 12,500`).
- Times MUST be shown in `Africa/Dar_es_Salaam`.
- Checkout MUST be mobile-money first: AzamPay with M-Pesa, Mixx by Yas, Airtel Money, HaloPesa
  and AzamPesa. Cash on Delivery and Lipa Namba must also be supported.

**Network resilience**
- The app MUST tolerate slow or flaky networks: sensible timeouts, retry on idempotent requests
  and cached network images.
- Every screen MUST have explicit loading, empty and error (with retry) states.

**Branding**
- The UI MUST follow MangiMall branding: navy `#0f2a4a`, teal `#2dd4bf`, control radius 12 and
  card radius 20, and the MangiMall logo.

Rationale: the target users are Tanzanian shoppers and sellers on mid-range Android phones over
mobile data.

## Quality Gates & Non-Functional Requirements

- **Static analysis**: `flutter analyze` MUST report zero issues before a chunk is considered done.
- **Tests**: `flutter test` MUST pass. Required coverage is:
  - unit tests for networking, auth/token refresh and business logic (money formatting, cart
    math, status mapping);
  - widget tests for each phase's key screens.
- **Configuration**: environments are `dev`, `staging` and `prod`, selected via `--dart-define`.
  - The dev Android emulator uses `http://10.0.2.2:8000/api/`.
  - Production uses `https://api.mangimall.com/api/`.
- **Performance**: lists MUST paginate with infinite scroll, never load unbounded collections. Images
  MUST be cached and sized appropriately.
- **Accessibility**: tap targets ≥ 48dp, semantic labels on icon-only buttons, and text that scales
  without layout breakage.
- **Platforms**: Android (primary) and iOS. Admin features are out of scope for this app.

## Development Workflow

- **Phase roadmap** (each phase is one Spec Kit feature under `specs/`):
  - 001 foundation + auth
  - 002 catalog browsing
  - 003 cart + checkout
  - 004 orders + tracking
  - 005 service bookings
  - 006 vendor app
  - 007 rider app
  - 008 notifications, polish and store release
- Each phase starts only after the previous phase has been reviewed and accepted.
- Backend changes a phase needs are specced and implemented in the emall repo under that repo's
  constitution, and are referenced from the mobile spec.
- Every screen, provider and API call MUST trace back to a requirement in the current phase's
  spec. No speculative features.

## Governance

This constitution supersedes ad hoc technical decisions for the mobile app. When a plan or task
conflicts with a principle, the plan or task MUST be revised; the principle is never silently
ignored.

**Amendments**
- Amendments are made by re-running `/speckit-constitution`.
- Each amendment MUST bump the version per semantic versioning:
  - MAJOR: a principle is removed or redefined incompatibly.
  - MINOR: a principle or section is added, or guidance is materially expanded.
  - PATCH: wording or clarification only.
- Each amendment MUST update `Last Amended`.

**Compliance review**
- Every `/speckit-plan` MUST include a Constitution Check against these principles.
- Every implementation chunk MUST be reviewed against them before it is accepted.

**Version**: 1.0.0 | **Ratified**: 2026-11-30 | **Last Amended**: 2026-11-30
