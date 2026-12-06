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
| Phone OTP / SMS provider | — (needed before phone numbers can be shown) | NOT DECIDED |

Never assume or pick the items marked NOT DECIDED. Propose options with trade-offs
and wait for a decision. Record each decision in this table once it's approved.

## Current stage
Updated 2026-12-06. Phase 0 foundations and Supabase Step 1 are merged into
`main` (PR #1, merge commit `bc6f7ec`), and the development connection check
(PR #2, merge commit `da1b29b`). Phase 1 (authentication and account) is
implemented and verified on `feature/phase-1-authentication`, pending review
and merge.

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
