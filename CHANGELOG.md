# Changelog

All notable project changes are documented here.

## Unreleased

### Added
- Built the initial Cupertino-first Flutter app shell with GoRouter and four persistent destinations.
- Added handwritten Riverpod settings, Arabic/English localization, RTL/LTR support, and monochrome light/dark themes.
- Persisted locale and theme preferences locally.
- Added the Home weekly calendar/streak header and a localized 2×2 Fast Action menu.
- Added Supabase email/password sign-up, sign-in, session-aware route protection, sign-out, and deep-link callback configuration.
- Added native runner bootstrap/deep-link scripts and Android/iOS CI build jobs.
- Added widget coverage for localization, RTL FAB anchoring, navigation, and Fast Actions.
- Added Phase 1 implementation notes and ADRs for local preferences and Supabase authentication.

### Notes
- Native runner directories and `pubspec.lock` still need to be generated and committed using the Flutter SDK.
- Live authentication and email-confirmation validation require an active Supabase project and its redirect allow-list configuration.
- Product logging flows remain intentionally out of scope until the mobile foundation passes its gates.
