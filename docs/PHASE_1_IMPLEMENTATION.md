# Phase 1 — Mobile Foundation

**Status:** In progress  
**Branch:** `phase-1/mobile-foundation`

## Initial implementation slice

- Flutter/Dart package baseline with pinned direct dependency versions.
- Cupertino-first application entry point; no Material product widgets or Material design system.
- GoRouter stateful shell with four persistent destinations.
- Handwritten Riverpod settings controller.
- English/Arabic locale switching and inherited RTL/LTR direction.
- Light/dark monochrome theme tokens.
- Basic accessible shell spacing and a physical-right anchored action affordance.

## Intentionally not implemented yet

- Native iOS/Android runner projects (must be generated and committed using the installed Flutter SDK).
- Authentication and Supabase client wiring (requires project URL and publishable key supplied through build-time configuration).
- Durable local database/offline queue.
- Final Home, Progress, AI Coach, Profile, Fast Action grid, food and workout flows.
- Production localization review, typography, and visual QA on devices.

## Local setup

1. Install Flutter stable 3.44+ and Dart 3.12+.
2. Generate native runners once: `flutter create --platforms=android,ios --project-name nourish .`
3. Run `flutter pub get`, `dart format lib test`, `flutter analyze`, and `flutter test`.
4. Commit the generated `android/`, `ios/`, and `pubspec.lock` files after reviewing them.

## Acceptance gates

- [ ] Native iOS and Android runners are committed.
- [ ] Lockfile is committed and dependencies are resolved.
- [ ] Format, analyze, and tests pass on the pinned Flutter stable toolchain.
- [ ] Route restoration and all four branches are tested.
- [ ] Locale switching changes direction correctly without moving the FAB from physical right.
- [ ] Safe-area and keyboard layouts are checked on compact and large devices.
- [ ] Auth/local persistence decisions have implementation ADRs before wiring.
