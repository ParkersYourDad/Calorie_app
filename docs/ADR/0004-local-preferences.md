# ADR 0004: Local preferences storage

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

The app needs to remember non-sensitive presentation preferences such as language and theme without requiring a signed-in account.

## Decision

Use `shared_preferences` for small, non-sensitive key-value preferences only. The first persisted values are locale and theme mode. Nutrition, activity, fasting, authentication tokens, and other sensitive records must not be stored through this preference layer.

## Consequences

- Preferences restore asynchronously at app startup and default safely when unavailable.
- User changes take precedence over a late startup restore.
- A separate local database and encrypted/offline strategy must be selected before storing health logs.
