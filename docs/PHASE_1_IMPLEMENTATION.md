# Phase 1 — Mobile Foundation

**Status:** Foundation implemented; CI/device validation and live Supabase validation remain open.  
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
- Native Android and iOS runner projects and the resolved pubspec.lock are committed to the repository.

## Remaining gates

- Re-run and complete CI on the latest Phase 1 + Phase 2 head; the first iOS job was delayed by a GitHub Actions service incident.
- Configure an active Supabase project, supply URL and publishable key at launch, and add `nourish://auth-callback` to the Auth redirect allow list.
- Run the full CI workflow and fix any compiler, analyzer, or test failures.
- Validate email confirmation, session restore, sign-out, and auth redirects against the active Supabase project.
- SQLite local domain storage is implemented in Phase 2; remote sync and Supabase migrations remain blocked until the project is active.
- Complete device QA for compact/large screens, keyboard, safe areas, accessibility, reduced motion, and Arabic typography.
- Replace Progress and AI Coach placeholders with their approved phase-specific screens when their implementation phase begins.

## Local setup

1. Install Flutter stable 3.50.2 (or newer compatible stable) and Dart 3.14+.
2. Resolve dependencies: `flutter pub get`.
3. Format and validate: `dart format lib test`, `flutter analyze --fatal-infos`, and `flutter test --reporter expanded`.
4. Build Android: `flutter build apk --debug`.
5. Build an iOS simulator app on macOS: `flutter build ios --simulator --no-codesign`.
6. Native runners and `pubspec.lock` are already tracked; review generated platform changes before modifying them.

## Supabase configuration

Pass the project URL and publishable key at launch:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Add `nourish://auth-callback` to the Supabase Auth redirect allow list. Never pass a secret/service-role key to the mobile app.

## Acceptance gates

- [x] Native iOS and Android runners are committed.
- [x] Lockfile is committed; dependency resolution is part of CI.
- [ ] Format, analyze, tests, Android build, and iOS simulator build pass.
- [ ] All four branches preserve their own navigation state.
- [ ] Locale switching changes direction correctly without moving the FAB from physical right.
- [ ] Fast Action menu opens, dismisses by backdrop/back/close, and does not cover navigation.
- [ ] Auth sign-up, sign-in, email confirmation, session restore, and sign-out pass against an active Supabase project.
- [ ] Safe-area and keyboard layouts are checked on compact and large devices.
- [x] A queryable SQLite local domain data store and manual schema versioning are implemented; remote migrations remain pending.
