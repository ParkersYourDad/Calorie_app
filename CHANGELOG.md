# Changelog

All notable project changes are documented here.

## Unreleased

### Added
- Added the Phase 2 local SQLite nutrition domain store, handwritten entities and repositories, manual food entry/search, meal logging, daily nutrient summaries, and editable nutrition goals.
- Added interactive week-day selection and meal item quantity edit/delete controls on the Home dashboard.
- Added SQLite FFI repository tests and a food-data provider licensing evaluation for global and Egyptian coverage.
- Built the initial Cupertino-first Flutter app shell with GoRouter and four persistent destinations.
- Added handwritten Riverpod settings, Arabic/English localization, RTL/LTR support, and monochrome light/dark themes.
- Persisted locale and theme preferences locally.
- Added the Home weekly calendar/streak header and a localized 2×2 Fast Action menu.
- Added Supabase email/password sign-up, sign-in, session-aware route protection, sign-out, and deep-link callback configuration.
- Added native runner bootstrap/deep-link scripts and Android/iOS CI build jobs.
- Added widget coverage for localization, RTL FAB anchoring, navigation, and Fast Actions.
- Added Phase 1 implementation notes and ADRs for local preferences and Supabase authentication.

### Notes
- Native iOS/Android runner directories and `pubspec.lock` are generated and committed; CI validation remains in progress.
- Live authentication and email-confirmation validation require an active Supabase project and its redirect allow-list configuration.
- Nutrition records currently remain local-only; remote Supabase schema deployment and sync are blocked while the connected project is paused.
