# Architecture Overview

**Status:** Proposed; implementation follows approval.

## System context
- Mobile client: Flutter/Dart, iOS and Android.
- Navigation: GoRouter.
- State and dependency management: Riverpod, handwritten providers.
- Backend: Supabase Auth, Postgres, Storage, Edge Functions.
- AI provider: Gemini invoked only from Edge Functions.
- Platform health: HealthKit on iOS; Health Connect on Android.
- Platform experiences: iOS Live Activities/Dynamic Island and Android notifications/widgets via native integrations where required.

## Client architecture
Feature-first modules with clear presentation, application, domain, and data responsibilities. Avoid unnecessary layers and cross-feature imports. Shared modules contain only stable cross-cutting capabilities.

## Data flow
UI -> application controller/provider -> domain use case/service -> repository interface -> data source (Supabase/local/platform). AI calls go through authenticated Edge Functions. The client never calls Gemini with a secret.

## State management
Use handwritten Riverpod providers. Keep state immutable where practical, side effects explicit, and lifecycle/disposal correct. No generator annotations.

## Backend boundaries
- Postgres is authoritative for persisted user records.
- RLS enforces user ownership.
- Edge Functions validate and orchestrate privileged/provider operations.
- Storage access is policy-controlled.
- Migrations are versioned.
- AI output is schema-validated and stored with provenance as appropriate.

## Reliability
- Offline-first capture queue for essential logs.
- Idempotency keys for writes, scheduled routines, and health ingestion.
- Explicit conflict policy and sync status.
- Time-zone-aware scheduling and date boundaries.
- Bounded retries and observable failures.

## Security and privacy
Least privilege, RLS, secret isolation, contextual permissions, data minimization, retention controls, and no sensitive payload logging by default.

## Quality attributes
Correctness, accessibility, localization, maintainability, testability, startup responsiveness, smooth motion, and predictable failure behavior.

## Deferred decisions
Exact package versions, local persistence technology, food provider selection, API schemas, database schema, Edge Function contracts, and native plugin choices must be decided in implementation ADRs after current documentation and compatibility review.
