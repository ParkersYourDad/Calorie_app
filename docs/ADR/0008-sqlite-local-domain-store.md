# ADR 0008: SQLite local domain store

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

Nutrition logging must be fast, resilient to network loss, and queryable on-device. The encrypted operation queue from Phase 1 is intentionally only a pending-sync queue; it is not a queryable domain database.

The application targets iOS and Android, uses manual Dart models, and prohibits code generation.

## Decision

- Use SQLite through `sqflite` for the mobile domain store.
- Use `sqflite_common_ffi` as a development dependency for deterministic database tests.
- Keep schema creation and upgrades as handwritten SQL with an explicit database version.
- Use transactions for food-log creation, item updates, and deletion.
- Scope every user-owned record by `owner_id`; repository methods require the owner ID.
- Store a nutrition snapshot on each logged item so historical logs do not change when a food catalog record changes.
- Store timestamps in UTC and also persist the local calendar date used for daily summaries.
- Rely on iOS/Android application-sandbox storage protection for the local database. The separate pending-sync queue remains AES-256-GCM encrypted with its key in platform secure storage.
- Do not add Drift, Freezed, build_runner, or any code-generation dependency.

## Consequences

- SQLite is the local source of truth for nutrition records; remote sync is asynchronous.
- Manual SQL migrations must be tested on both fresh and upgraded databases.
- A future security review must confirm iOS file-protection behavior and Android backup exclusions before production release.
- The encrypted operation queue remains separate from the queryable SQLite database.
