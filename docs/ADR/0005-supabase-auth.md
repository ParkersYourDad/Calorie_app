# ADR 0005: Supabase client configuration and email authentication

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

Nourish uses Supabase Auth. The mobile client needs project configuration without embedding backend secrets in source control.

## Decision

- Use the stable `supabase_flutter` client.
- Supply `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` as compile-time build values.
- Use the publishable key only in the mobile client; never embed a Supabase secret/service-role key.
- Implement email/password sign-up, sign-in, session-aware route guards, and sign-out.
- Use the `nourish://auth-callback` deep link for email confirmation.
- Add that callback URL to the Supabase Auth redirect allow list before testing confirmation flows.

## Consequences

- The app can run its unauthenticated foundation shell without Supabase configuration, but account flows remain unavailable.
- A real Supabase project must be active and configured before end-to-end auth validation.
- RLS and backend ownership policies remain mandatory; client route guards are not authorization.
