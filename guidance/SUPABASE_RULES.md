# Supabase Rules

- Verify current Supabase documentation before implementing product-specific backend behavior.
- Keep migrations as the source of truth for schema changes.
- Enable RLS on every exposed table containing user or application data.
- Policies must enforce row ownership, not merely authenticated role membership.
- Never expose service_role or secret keys in the app.
- Use least-privilege grants and Storage policies.
- Avoid SECURITY DEFINER unless justified, isolated, and reviewed.
- Treat user metadata as untrusted for authorization.
- Use idempotency for retried writes, scheduled routines, and sync ingestion.
- Verify schema changes and run security/performance advisors after relevant changes.
- Keep backend contracts versioned and documented.
