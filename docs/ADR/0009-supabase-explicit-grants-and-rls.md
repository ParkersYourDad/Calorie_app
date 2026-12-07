# ADR 0009: Explicit Supabase grants and row-level security

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

Supabase's current Data API security model uses both Postgres grants and RLS. Platform defaults for automatic grants are changing, and tables are not considered safely exposed merely because a policy exists.

## Decision

- Enable RLS on every exposed user-owned table.
- Explicitly grant only required operations to `authenticated`.
- Do not grant `anon` access to private nutrition records.
- Put `TO authenticated` on policies and use `(select auth.uid()) = owner_id`.
- Add indexes for owner IDs and policy filters.
- Keep internal tables and privileged helper functions outside exposed schemas.
- Keep the service-role key exclusively in trusted server environments.

## Consequences

- Each migration must include table creation, grants, RLS, policies, and indexes together.
- Remote migration deployment is blocked until the intended Supabase project is active and explicitly approved for use.
