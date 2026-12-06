# CLAUDE.md — AgriConnect (कृषीकनेक्ट)

## Project overview
AgriConnect is an Android marketplace app that connects farmers with agricultural
service providers, starting with Western Maharashtra.

Initial service categories:
1. Agricultural machinery rental
2. Agricultural consultants
3. Drone spraying services

Target users: farmers and service providers who speak Marathi or English.
Expect varied digital literacy, low-end Android devices and unreliable rural internet.

## Tech stack
| Area            | Decision                    | Status      |
|-----------------|-----------------------------|-------------|
| Mobile          | Flutter + Dart              | Decided     |
| Platform        | Android (first)             | Decided     |
| IDE             | VS Code                     | Decided     |
| Coding agent    | Claude Code                 | Decided     |
| Version control | Git + GitHub (feature branches, PRs to `main`; see CONTRIBUTING.md) | Decided |
| Architecture    | Feature-first; repository interfaces; go_router; gen-l10n | Decided |
| State mgmt      | Riverpod 3 without code generation, automatic retry off | Decided |
| Backend         | Supabase (hosted)           | Decided     |
| Database        | Supabase Postgres with row-level security | Decided (Phase 1 migration applied to the development project only, 2026-12-06) |
| API design      | `supabase_flutter` client: PostgREST tables and SQL (RPC) functions | Decided |
| Auth            | Supabase Auth with email + password; email links return via `in.teamkrushimitra.agriconnect://auth-callback` (PKCE); after a password reset every session is revoked and the user logs in again with the new password | Decided 2026-12-06 for Phase 1 (configured on the development project; custom SMTP still needed before public registration). Native Google Sign-In: earlier plan, not scheduled |
| Roles           | One account can hold `farmer` and `service_provider`; roles live only in the database (`user_roles`), added only through `add_my_role`; the provider role is not verification | Decided 2026-12-06 |
| Session storage | Encrypted on device (`flutter_secure_storage`): the session and the PKCE verifier of email links | Decided (verifier encryption added 2026-12-06) |
| Environments    | Existing Supabase project (Team KrushiMitra) = development for now; a separate, clean production project is created before real-user field testing | Decided (2026-12-06; production project not yet created) |
| Location data   | Bundled in the app behind a `LocationRepository`; app codes are the Phase 1 district codes; official source proposed: Government of India Local Government Directory (LGD) | Decided 2026-12-06 for Phase 2: 5 pilot districts only; talukas and villages wait for verified LGD data and a confirmed licence |
| Service listings | Behind a `ServiceCatalogRepository`; no Supabase tables in Phase 2; demo catalogue only in explicitly enabled debug builds | Decided 2026-12-06 for Phase 2 |
| Phone OTP / SMS provider | — (needed before phone numbers can be shown) | NOT DECIDED |

Never assume or pick the items marked NOT DECIDED. Propose options with trade-offs
and wait for a decision. Record each decision in this table once it's approved.

## Current stage
Updated 2026-12-06. Phase 0 foundations and Supabase Step 1 are merged into
`main` (PR #1, merge commit `bc6f7ec`), and the development connection check
(PR #2, merge commit `da1b29b`). Phase 1 (authentication and account) is
merged into `main` (PR #3, merge commit `0fcf287`). Phase 2 (location and
farmer service discovery) is implemented and reviewed on
`feature/phase-2-discovery`, not yet committed: implementation and defect
review are complete, awaiting Git operations. See "Phase 2" below.

- Flutter 3.47.1 / Dart 3.13.1, Android only
- Application ID: `in.teamkrushimitra.agriconnect` (final, do not change)
- Kotlin package is written as `` `in`.teamkrushimitra.agriconnect `` because
  `in` is a Kotlin keyword (generated correctly by Flutter)
- Toolchain: Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0, compileSdk 37 (required by
  `flutter_secure_storage` 11), targetSdk 36, minSdk 24
- `kotlin.incremental=false` in `android/gradle.properties` works around a
  Windows cross-drive Kotlin build failure
- Phase 0: localization (en, mr), theme, routing, shared state widgets,
  Western-digit formatters
- Supabase Step 1: `supabase_flutter` and `flutter_secure_storage`, validated
  build configuration (`config/*.local.json`), encrypted session storage,
  backups and device transfer disabled
- Without a local config file the app runs with no backend
- Phase 1: email/password registration and login, session restore, sign-out,
  password reset by email link, route guards, profile (name, district,
  language; no phone number), farmer/service-provider roles from the
  database, remembered active mode (display only), in-app EN/MR switch
- Phase 1 security: only the exact PKCE callback link (code or error) is
  accepted; an interrupted password reset survives an app restart; a saved
  new password signs the account out everywhere; the PKCE verifier is
  stored encrypted, and a request Supabase refuses (for example "too many
  attempts") keeps the link of the email sent earlier working
- Phase 1 database: `supabase/migrations/20261206000001_phase1_profiles_roles.sql`
  is applied to the development project (never re-apply it). All 15 checks
  in `supabase/tests/phase1_rls_checks.sql` passed there and on a local
  Supabase Postgres; the script rolls back everything it creates
- Development project auth settings: email provider and sign-ups on, email
  confirmation on, anonymous sign-ins off, phone sign-in off, passwords at
  least 8 characters with letters and digits, redirect URL exactly
  `in.teamkrushimitra.agriconnect://auth-callback`, default rate limits,
  default Supabase email sender. The dashboard shows a PRODUCTION badge, but
  this project is the development project
- Verified live on the development project with two team test accounts:
  registration, email confirmation, login, profile, farmer and
  service-provider roles on one account, mode switching and its persistence
- Limitations:
  - Live password recovery is still PENDING (blocked by the email rate
    limit): a fresh reset email, the app opening from its link, saving a
    new password, being signed out, and logging in with the new password
    have not been verified end to end
  - Custom SMTP is not configured; the default sender's very low email
    limit makes it unusable beyond the team. Required before public
    registration
  - After a global sign-out, refresh tokens are revoked, but access tokens
    already issued stay valid until they expire (Supabase default: 1 hour)
  - Email links open the app only on the phone where the request was made
    (PKCE); opened elsewhere, the browser stays blank, although a
    confirmation still takes effect
- Not yet done: the production Supabase project, phone verification (OTP)
- Tests: format, analyze and `flutter test` pass; the read-only Supabase
  connection integration test passes; the debug and release APKs build

Do not add application features without an approved plan.
The existing Supabase project is the development project: never put real
farmers' or providers' data in it. Never connect a development build to the
future production project.

## Pending readiness checklist
Outstanding tasks that are separate from the feature phases. Do not perform
them without separate approval, and never mark one complete unless the
project owner confirms it is done. Keep this list visible in every phase plan.

- [ ] 1. Complete live password-recovery end-to-end testing.
- [ ] 2. Configure custom SMTP before public registration.
- [ ] 3. Create a separate production Supabase project before field testing.
- [ ] 4. Configure proper release signing before a Play Store release (the
  release APK is still signed with the debug key).
- [ ] 5. Consider GitHub Actions CI for formatting, analysis and tests
  (subject to approval).
- [ ] 6. Address the access-token expiry limitation (access tokens stay
  valid until they expire after a global sign-out) during security hardening.

## Phase 2 — location and farmer service discovery
Approved 2026-12-06. Branch `feature/phase-2-discovery` (from `main` at
`0fcf287`).

### Objective
A farmer-facing discovery experience. Farmers can open the app without
logging in, choose their district, browse the three MVP categories, search
and filter listings, compare the information on the listing cards, view
read-only service details, and switch between Marathi and English. Booking
and service requests are Phase 3.

### Approved decisions
| ID  | Decision |
|-----|----------|
| D1  | Signed-out users open the farmer home at `/browse`; login is optional for browsing |
| D2  | LGD is the proposed official location source. Five pilot districts first (Sangli, Kolhapur, Satara, Pune, Solapur); talukas and villages wait for verified data and licence approval |
| D3  | The farmer home replaces `PlaceholderHomeScreen`; delete it only after its references are checked and its tests moved |
| D4  | No state-selection step while Maharashtra is the only pilot state; the model still supports states |
| D5  | The selected location is saved in encrypted local storage on the phone only; never uploaded to Supabase or the profile |
| D6  | No Supabase listing or location tables in Phase 2; repository interfaces with demo and unavailable implementations |
| D7  | Demo listings are honest and clearly labelled ("Demo listing – not a real service"), with sample provider names, illustrative prices and no verification, ratings, reviews or contact details |
| D8  | Service details are read-only: no booking, request or "coming soon" action |
| D9  | A signed-in farmer's profile district is suggested only when no location is saved, and only applied after confirmation |
| D10 | Provider mode stays unchanged |
| D11 | Price filtering and price sorting work only within one price unit; "On request" is never treated as ₹0 |
| D12 | The six pending readiness tasks stay in this file |
| D13 | The selected location is kept after sign-out; the picker offers "Clear location" |
| D14 | Demo listings appear only in debug builds, outside production, with `AGRICONNECT_DEMO_CATALOG=true` (default `false`); release builds always use the unavailable catalogue |
| D15 | Marathi translations are reviewed after each major UI step (farmer home, location picker, listings and search, filters, details) |

### Architecture
- `lib/core/text/localized_text.dart`: `LocalizedText` (English, optional
  Marathi; falls back to English, never an invented translation)
- `lib/features/location/` (domain, data, application, presentation):
  `AdminArea`, `AreaLevel` (state, district, taluka, village),
  `SelectedLocation`, `LocationRepository`, bundled data in
  `assets/locations/locations.json`, encrypted `SelectedLocationStore`
- `lib/features/discovery/` (domain, data, application, presentation,
  widgets): `ServiceCategory` (exactly three), `Pricing`/`PriceUnit` (per
  hour, per acre, per day, per visit, on request), `ServiceListing` (with an
  explicit `isDemo`), `ProviderSummary` (id and display name only),
  `VerificationStatus` (`notVerified` only), `ServiceQuery` (pure Dart
  search, filtering and sorting), `ServiceCatalogRepository`
- Public routes: `/browse`, `/browse/location`, `/browse/category/:category`,
  `/browse/category/:category/service/:id`
- `authRedirect` stays the only navigation guard; the password-recovery
  check stays first and onboarding stays enforced. A login started from a
  browse screen returns there after onboarding through an in-memory return
  path that only accepts `/browse` paths, and is cleared after use, on
  sign-out and when a password reset starts. The login screen is opened
  with `go` (a pushed login screen would hide the sign-in redirect);
  leaving it (system back or "Continue without logging in") returns to the
  remembered browse screen, or to `/browse`
- Demo release safety: compile-time flag, runtime guard in the demo
  repository, automated tests of every gate combination, and a check of the
  release APK for demo markers
- No new packages, no Phase 1 schema or migration changes, no changes to
  auth, account or role logic beyond navigation

### Implementation sequence and status
Steps 1 and 2 were reviewed one at a time; Steps 3–10 were approved to run
continuously and were reviewed together. Implementation and defect review
are complete; awaiting Git operations (commit, push, PR). Nothing is
committed yet.

| Step | Scope | Status |
|------|-------|--------|
| 1  | Branch and documentation | Approved |
| 2  | Domain models and interfaces | Approved |
| 3  | Location data and encrypted persistence | Done, reviewed |
| 4  | Demo catalogue and release safety | Done, reviewed |
| 5  | Farmer home, public browsing, navigation and login return | Done, reviewed (`PlaceholderHomeScreen` removed, tests moved) |
| 6  | Location picker and profile suggestion | Done, reviewed |
| 7  | Service listings and search | Done, reviewed |
| 8  | Filters and pricing | Done, reviewed |
| 9  | Service details | Done, reviewed |
| 10 | Complete Phase 2 verification | Done, reviewed (see below) |

Step 10 results (2026-12-06): format, analyze and 571 tests pass; debug,
demo debug, profile and release APKs build; the release APK (with and
without `AGRICONNECT_DEMO_CATALOG=true`, byte-identical) and the profile
APK contain no demo markers, the demo debug APK does; emulator checks in
English and Marathi, at 200% font, location persistence and clearing. A
release APK cannot be started on a device yet: release builds require the
production backend configuration (Phase 1 rule), and that project does not
exist yet.

Independent audit (2026-12-06), read-only review of the whole Phase 2
diff. Findings fixed and reviewed, each with regression tests:
- H1 (High): signing out, or a session ending, while Account or Edit
  profile was open on top of the public `/browse` left the Account screen
  on an endless spinner (the redirect only sees the bottom screen of a
  pushed stack). The router now leaves such a protected top screen for
  `/browse` after sign-out.
- M1 (Medium): `tool/check_demo_excluded.dart` falsely passed an APK file
  scanned directly (compressed contents). APK, AAB and ZIP inputs are now
  refused with exit code 2; CONTRIBUTING.md documents the extract-first
  procedure.
- M2 (Medium): the tool passed with no files scanned. A valid scan now
  requires compiled app code (`libapp.so` or `kernel_blob.bin`); otherwise
  exit code 2.
- L1 (Low): the search normalizer's invisible zero-width characters are
  written as escapes (`\u200C`, `\u200D`).
- L3 (Low): the profile-district suggestion appears only in farmer mode
  (never for provider-only accounts, nor in provider mode).

Remaining Phase 2 limitations (not fixed, by decision):
- L2: search does not apply Unicode normalization, so a Marathi word typed
  in a different but equivalent character form (for example nukta forms)
  may not match.
- L4: on a small phone at 200% text, the demo notice pushes the search box
  below the first screen (demo debug builds only).
- Emulator verification outstanding: the H1 sign-out and session-expiry
  paths and the login return are verified by automated tests only, not
  against the hosted development project; and a release APK cannot be
  started on a device until the production project exists.

### Testing requirements
- Unit: location model and hierarchy, selected-location validation,
  encrypted persistence (corrupt and outdated data), categories, English and
  Marathi search, location matching, price units and ranges, "On request",
  demo repository invariants, every demo-gate combination, return-path
  safety
- Router: signed-out browsing, protected account screens, login from browse
  and return after onboarding, password recovery still locked, farmer mode
  shows the farmer home, provider mode unchanged, builds without a backend
  can browse
- Widget: farmer home, category cards, location picker, profile suggestion,
  listing screen, search and filters, details, demo labels, no
  booking/request button, Marathi, 200% text, small screen, loading, error
  and empty states
- Final: format, analyze, full test suite, debug APK, release APK
  demo-exclusion check, demo-enabled debug APK, emulator checks in English
  and Marathi

### Out of scope for Phase 2
Booking and service requests; provider dashboards and listing management;
payments, chat, notifications, ratings and reviews; verification workflows
and badges; maps and GPS; Supabase tables, migrations or setting changes;
uploading the location or saving it to the profile; new service categories;
changes to Phase 1 auth, account, role logic or schema; a side-by-side
compare screen; taluka and village data (needs a separate plan once the LGD
files, source, date and licence are confirmed and the data validates); the
pending readiness tasks.

## Mandatory workflow (every significant task)
1. Understand the requirement. Ask clarifying questions if anything is unclear.
2. Inspect the relevant existing files and project structure.
3. Prepare a detailed implementation plan.
4. List each file to be created or modified, and why.
5. Identify dependencies, risks and architectural decisions.
6. **STOP and wait for explicit approval.**
7. Implement only the approved changes. Do not expand the scope.
8. Run the appropriate tests and checks (`flutter analyze`, `flutter test`, etc.).
9. Report what was done, test results and any remaining issues.

A "significant task" is anything beyond a trivial fix: new features, new files,
new dependencies, structural changes, configuration changes.
When unsure whether a task is significant, treat it as significant.

## Non-negotiable rules
- Never start implementing without explicit approval.
- Never generate the whole application, or large parts of it, in one step. Work in small increments that can be reviewed.
- Never assume backend technologies, API endpoints or database schemas.
- Never overwrite, delete or restructure existing files without approval.
- Never claim tests passed unless they were actually run. Report real output.
- Avoid unnecessary dependencies. Justify every new package (purpose, maintenance status, alternatives).
- Explain technical decisions in plain language.

## Engineering standards
- **Code quality:** clean, modular, maintainable code. Follow Effective Dart and the `flutter_lints` rules. Keep widgets small. Separate the UI from business logic.
- **Security:** never hardcode secrets or API keys. Never commit credentials. Validate all user input. Protect farmers' personal data (phone numbers, location, land details).
- **Performance:** target low-end Android devices and slow or unreliable networks. Keep the app size small. Plan for offline-friendly behaviour where practical.
- **Accessibility:** large touch targets, good contrast, screen-reader labels, support for system font scaling, and icons alongside text for users with low literacy.

## Localization (Marathi + English)
- Every user-facing string goes through Flutter localization (ARB files). No hardcoded UI text.
- Marathi (`mr`) and English (`en`) are both first-class. Neither one is an afterthought.
- Check layouts with Marathi text, which can be longer or taller than English.
- Use locale-aware formatting for dates, numbers and currency (₹).

## Git conventions (once the repository is set up)
- Commit or push only when asked.
- Small, focused commits with clear messages.

### Secrets and credentials — never commit
These grant access or signing ability and must stay out of the repository
(add them to `.gitignore`):
- Android signing keystores (`*.jks`, `*.keystore`) and `android/key.properties`
- Environment files holding real secret values (`.env`, `.env.*`), except a
  `.env.example` that contains placeholder values only
- Private keys and certificates (`*.pem`, `*.p12`, `*.key`)
- Server-side or service-account credential files (e.g. `*service-account*.json`)
- API secret keys, access tokens, passwords and database connection strings, in any file
- Supabase secret keys (`sb_secret_...`) and `service_role` keys: these must
  never be in the app or the repository (the app rejects them at startup)
- `android/local.properties` (machine-specific paths, generated locally)
- `config/*.local.json` (each developer's backend configuration; holds only the
  publishable key, but is kept local so environments are never mixed)

### Normal configuration — commit as usual
These describe how the project builds and runs and contain no secrets:
- `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `l10n.yaml`
- ARB localization files
- `config/supabase.example.json` (placeholder values only)
- Gradle build files and `AndroidManifest.xml`, provided no secrets are embedded in them
- `.gitignore`, VS Code workspace settings shared by the team

### When unsure
Client-side config files for third-party services can contain only public
identifiers, or real secrets, depending on the service. Before committing any such
file, check what it contains, explain whether it is a secret, and ask for approval.
If a secret is ever committed by mistake, report it immediately: it must be
rotated, not just deleted from the latest commit.

## Communication
- The user approves every plan before work starts. Present plans clearly and briefly.
- Say what you're unsure about. Flag risks early.
- Keep this file up to date when decisions are made (with approval).
