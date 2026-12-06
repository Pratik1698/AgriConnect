# Contributing to AgriConnect

Thank you for contributing to **AgriConnect (कृषीकनेक्ट)**.

AgriConnect is a farmer-focused agricultural services marketplace. The
initial MVP focuses on three service categories:

1.  Agricultural machinery rental
2.  Agricultural consultants
3.  Drone spraying services

This guide explains how our team collaborates, makes changes, tests the
app, and merges work safely.

## 1. Core team rules

-   Keep `main` stable and buildable.
-   Do not push feature work directly to `main`.
-   Work on a separate branch for each task or feature.
-   Open a Pull Request (PR) to merge work into `main`.
-   Ask for review before merging.
-   Do not commit secrets, passwords, API keys, signing keys, private
    documents, or personal data.
-   Do not introduce a new package, change architecture, or expand the
    MVP scope without discussing it with the team.
-   Follow the project's `CLAUDE.md` and existing code conventions.

## 2. Before starting work

Clone the repository once:

``` bash
git clone https://github.com/Pratik1698/AgriConnect.git
cd AgriConnect
```

Before starting each new task, update your local `main`:

``` bash
git switch main
git pull origin main
```

## 3. Create a feature branch

Create a branch from the latest `main`. Use a descriptive name:

``` bash
git switch -c feature/short-feature-name
```

Branch naming examples:

-   `feature/farmer-home`
-   `feature/provider-profile`
-   `feature/service-request-form`
-   `fix/localization-overflow`
-   `test/location-picker`
-   `docs/contribution-guide`

Use these prefixes:

  Prefix        Purpose
  ------------- ------------------------------------------------------
  `feature/`    New functionality
  `fix/`        Bug fixes
  `test/`       Test-only changes
  `docs/`       Documentation
  `refactor/`   Code restructuring without intended behavior changes

Keep each branch focused on one task. Avoid mixing unrelated changes.

## 4. Development guidelines

-   Use Flutter and Dart as configured in the project.
-   Follow the existing feature-first folder structure.
-   Keep UI, state management, repositories, and models in their
    appropriate layers.
-   Use Riverpod for state management and `go_router` for navigation,
    following existing project patterns.
-   Use the app's localization system for user-facing text. Add or
    update both English (`en`) and Marathi (`mr`) translations when
    adding visible text.
-   Use shared formatting helpers for currency, dates, and times instead
    of creating inconsistent formatting.
-   Keep farmer-facing language simple and accessible.
-   Do not add a backend, authentication provider, database, or external
    service without an agreed team decision.
-   Do not add service categories beyond the approved MVP categories
    without team approval.
-   Add or update tests for changed behavior.

### Local backend configuration (Supabase)

The app reads its backend settings at build time from a local JSON file.
Without one, it runs with no backend, which is enough for most UI work and
for all automated tests.

1.  Copy `config/supabase.example.json` to
    `config/supabase.dev.local.json`.
2.  Fill in the **development** project's URL and **publishable** key
    (`sb_publishable_...`). Ask the maintainer for them.
3.  Run the app with:

``` bash
flutter run --dart-define-from-file=config/supabase.dev.local.json
```

Rules:

-   `config/*.local.json` files are ignored by Git. Never commit them.
-   Use only the publishable key. Never put a secret key (`sb_secret_...`)
    or a `service_role` key in the app or in any file in this repository;
    the app refuses to start if one is supplied.
-   Development builds must use the development project. Only release
    builds use `config/supabase.prod.local.json` (`APP_ENV` `prod`), and
    release builds refuse to start with any other environment.

### Demo service catalogue (debug builds only)

There are no real service listings yet. To see the listing screens with
clearly labelled sample data, run a **debug** build with:

``` bash
flutter run --dart-define=AGRICONNECT_DEMO_CATALOG=true
```

(It can be combined with `--dart-define-from-file=...`.) The demo
catalogue is shown only when the flag is `true`, the build is a debug
build, and `APP_ENV` is not `prod`. Release builds always use the empty
catalogue, even if the flag is passed.

Before sharing a release APK, check that no demo data is inside it. The
check scans the **extracted** APK, in a fresh, empty folder:

``` bash
flutter build apk --release
rm -rf build/apk-check && mkdir -p build/apk-check
unzip -o -q build/app/outputs/flutter-apk/app-release.apk -d build/apk-check
dart run tool/check_demo_excluded.dart --expect=absent build/apk-check
```

On Windows PowerShell, extract it with:

``` powershell
Remove-Item -Recurse -Force build/apk-check -ErrorAction SilentlyContinue
Copy-Item build/app/outputs/flutter-apk/app-release.apk build/app-release.zip
Expand-Archive build/app-release.zip -DestinationPath build/apk-check -Force
dart run tool/check_demo_excluded.dart --expect=absent build/apk-check
```

`-o` and `-Force` are needed on Windows: a few resource images in the APK
have names that differ only in letter case, and Windows treats them as the
same file. This does not affect the check, which needs the compiled app
code; those file names are unique.

Read the result by its exit code:

-   `0` and `OK: demo text absent as expected.`: the check passed.
-   `1`: demo text was found. Do not share the APK.
-   `2`: the check could not run, so it proves nothing. For example the
    path is missing, the folder is empty, or it holds no compiled app code
    (`libapp.so` in release builds). Scan the whole extracted folder.

Scanning the APK (or an AAB or ZIP) file itself is **not** valid: its
contents are compressed, so demo text could be missed. The tool refuses
archives with exit code `2`.

To see that the check can find demo text, extract a debug APK built with
`--dart-define=AGRICONNECT_DEMO_CATALOG=true` the same way and run the
tool with `--expect=present` on that folder.

## 5. Run checks before opening a Pull Request

From the project root, run:

``` bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Fix issues caused by your changes before opening the PR. In the PR
description, report which commands you ran and whether they passed. Do
not claim a check passed unless you actually ran it.

## 6. Commit your changes

Review the files you are about to commit:

``` bash
git status
git diff
```

Stage and commit only files related to your task:

``` bash
git add <file-or-folder>
git commit -m "Add short description of change"
```

Commit message examples:

-   `Add farmer home screen`
-   `Fix Marathi text overflow`
-   `Add provider profile tests`
-   `Update contribution guide`

Avoid vague messages such as `changes`, `update`, or `final`.

## 7. Push your branch

``` bash
git push -u origin feature/short-feature-name
```

For later updates to the same branch:

``` bash
git push
```

## 8. Open a Pull Request

On GitHub:

1.  Open the AgriConnect repository.
2.  Select **Compare & pull request** for your branch.
3.  Set the base branch to `main`.
4.  Give the PR a clear title and explain what changed.
5.  Link the related task or issue if one exists.
6.  Add screenshots for UI changes where useful.
7.  Mention tests and checks actually run.
8.  Request review from a teammate.

### Pull Request description template

``` text
## What changed?
- 

## Why was this change needed?
- 

## Screenshots (for UI changes)
- 

## Checks run
- [ ] dart format --output=none --set-exit-if-changed .
- [ ] flutter analyze
- [ ] flutter test
- [ ] flutter build apk --debug

## Notes / risks
- 
```

Do not merge until the required review is complete and any requested
changes are addressed. The repository maintainer or designated reviewer
merges approved PRs into `main`.

## 9. Keep your branch up to date

If `main` changes while you are working, update your branch carefully:

``` bash
git switch main
git pull origin main
git switch feature/short-feature-name
git merge main
```

Resolve conflicts deliberately. Do not discard another teammate's work
just to make a conflict disappear. Run the relevant checks again after
resolving conflicts.

## 10. Security and project data

Never commit:

-   API keys, access tokens, passwords, or private credentials
-   Android signing keys or keystores
-   Production database credentials or private connection strings
-   `.env` files containing secrets
-   Private provider/customer information or survey responses that
    identify individuals

If a secret is accidentally committed, tell the repository maintainer
immediately. Removing it in a later commit does not make the exposed
secret safe; it may need to be revoked or rotated.

## 11. Questions and coordination

Before making a change that affects architecture, shared models,
routing, localization conventions, dependencies, security, or MVP scope,
discuss it with the team first.

When working on shared files, coordinate with teammates to avoid
overlapping edits. Keep PRs small enough to review and explain.

Thank you for helping build AgriConnect.
