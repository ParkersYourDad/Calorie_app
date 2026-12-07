# Nourish

A mobile-first nutrition and wellbeing companion for iOS and Android.

> **Project status:** Phase 1 and Phase 2 implementation are in progress on `phase-1/mobile-foundation` and `phase-2/nutrition-mvp`.

## Product direction

Nourish helps people track food, nutrition, hydration, activity, and intermittent fasting with minimal effort. AI assists with food understanding, but users remain in control of every health log.

## Approved product decisions

- **Platforms:** iOS and Android only. No web or desktop app.
- **Audience:** Global from day one.
- **Languages:** English and Arabic, including full RTL support.
- **Visual direction:** Premium monochrome minimalism; rounded geometry, calm surfaces, purposeful motion.
- **Client:** Flutter and Dart, GoRouter, Riverpod, feature-first architecture.
- **Backend:** Supabase (Postgres, Auth, Storage, Edge Functions).
- **AI:** Gemini called only from trusted server-side Edge Functions.
- **Architecture constraints:** No code generation, no Freezed, no build_runner.
- **UI constraint:** Do not use Material Design as the product design system or use Material UI components for product screens.
- **Food data:** Hybrid global and regional/local food data strategy.

## Documentation

Start with:
1. [Product Constitution](docs/PRODUCT_CONSTITUTION.md)
2. [Product Requirements](docs/PRODUCT_REQUIREMENTS.md)
3. [Architecture](docs/ARCHITECTURE.md)
4. [Design System](docs/DESIGN_SYSTEM.md)
5. [Acceptance Criteria](docs/ACCEPTANCE_CRITERIA.md)
6. [Master Agent Guidance](AGENTS.md)

## Current milestone

Phase 0 established the product and engineering baseline. Phase 1 provides the Flutter mobile foundation; Phase 2 adds local-first nutrition logging. See [Phase 1 implementation](docs/PHASE_1_IMPLEMENTATION.md) and [Phase 2 implementation](docs/PHASE_2_IMPLEMENTATION.md).

## Running locally

Install Flutter stable 3.50.2 or newer, then generate native runners and deep-link configuration with `bash tool/bootstrap_platforms.sh`. Run `flutter pub get`, `flutter analyze`, and `flutter test`.

To enable Supabase authentication, pass `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` using `--dart-define`. Sessions and PKCE verifiers use platform secure storage. Never pass a service-role/secret key to the app. See [Phase 1 implementation notes](docs/PHASE_1_IMPLEMENTATION.md).

## Security

Never commit API keys, service-role credentials, signing keys, user health data, or production secrets. Gemini credentials belong in Supabase Edge Function secrets, never in the mobile app.
