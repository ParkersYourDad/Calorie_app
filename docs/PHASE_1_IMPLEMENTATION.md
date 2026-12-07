# Phase 1 — Mobile Foundation

**Status:** In progress — implementation slice is in place; native build and live backend validation remain open.  
**Branch:** `phase-1/mobile-foundation`

## Implemented

- Flutter/Dart package baseline with compatible, current dependency constraints.
- Cupertino-first application bootstrap using the official standalone `cupertino_ui` package; no Material product widgets or Material UI dependency.
- GoRouter stateful shell with four persistent destinations.
- Handwritten Riverpod settings controller.
- English/Arabic strings and inherited RTL/LTR direction.
- Premium monochrome light/dark theme tokens.
- Persisted locale and theme preferences using SharedPreferences (non-sensitive preferences only).
- Home header with a seven-day weekly calendar shell and non-assertive streak placeholder.
- Floating four-destination navigation and physical-right Fast Action FAB.
- Localized 2×2 Fast Action menu with the four approved destinations.
- Supabase email/password repository, sign-in/create-account UI, session-aware route guard, and sign-out.
- Compile-time Supabase URL/publishable-key configuration; no service-role key in the app.
- Supabase session and PKCE verifier stored with platform secure storage; Android backup disabled and minSdk set to 24 by the native bootstrap script.
- Encrypted offline operation queue using AES-256-GCM, a secure-storage key, idempotency, retry scheduling, and fail-closed key-loss behavior.
- `nourish://auth-callback` deep-link setup script for generated Android and iOS runners.
- Widget tests for localization, RTL/FAB positioning, navigation, and the Fast Action menu.
- GitHub Actions jobs for formatting, analysis, tests, Android debug build, and iOS simulator build.

## Remaining gates

- Native `android/` and `ios/` runner directories must be generated locally and committed; CI generates them temporarily for build validation.
- Resolve dependencies and commit `pubspec.lock` from the pinned Flutter toolchain.
- Configure an active Supabase project, supply URL and publishable key at launch, and add `nourish://auth-callback` to the Auth redirect allow list.
- Run the full CI workflow and fix any compiler, analyzer, or test failures.
- Validate email confirmation, session restore, sign-out, and auth redirects against the active Supabase project.
- Select and implement a durable local database/offline queue before storing health records.
- Complete device QA for compact/large screens, keyboard, safe areas, accessibility, reduced motion, and Arabic typography.
- Replace Progress and AI Coach placeholders with their approved phase-specific screens when their implementation phase begins.

## Local setup

1. Install Flutter stable 3.50.2 (or newer compatible stable) and Dart 3.14+.
2. Generate native runners and configure auth deep links: `bash tool/bootstrap_platforms.sh`.
3. Resolve dependencies: `flutter pub get`.
4. Format and validate: `dart format lib test`, `flutter analyze --fatal-infos`, and `flutter test --reporter expanded`.
5. Build Android: `flutter build apk --debug`.
6. Build an iOS simulator app on macOS: `flutter build ios --simulator --no-codesign`.
7. Commit `android/`, `ios/`, and `pubspec.lock` after reviewing generated files.

## Supabase configuration

Pass the project URL and publishable key at launch:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Add `nourish://auth-callback` to the Supabase Auth redirect allow list. Never pass a secret/service-role key to the mobile app.

## Acceptance gates

- [ ] Native iOS and Android runners are committed.
- [ ] Lockfile is committed and dependencies are resolved.
- [ ] Format, analyze, tests, Android build, and iOS simulator build pass.
- [ ] All four branches preserve their own navigation state.
- [ ] Locale switching changes direction correctly without moving the FAB from physical right.
- [ ] Fast Action menu opens, dismisses by backdrop/back/close, and does not cover navigation.
- [ ] Auth sign-up, sign-in, email confirmation, session restore, and sign-out pass against an active Supabase project.
- [ ] Safe-area and keyboard layouts are checked on compact and large devices.
- [ ] A queryable local domain data store and migrations are selected before health records are persisted.
