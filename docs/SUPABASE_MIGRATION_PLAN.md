# Supabase Migration Plan

## Current state

The connected Supabase project is paused. Do not restore it or create a replacement project without explicit approval because that may have billing consequences. Phase 2 can continue against SQLite and local tests.

## Migration workflow

1. Install and pin the Supabase CLI in the development environment.
2. Generate each migration filename with `supabase migration new <description>`; do not hand-invent timestamped migration filenames.
3. Add SQL to the generated file.
4. Validate with a local Supabase stack and `supabase db reset`.
5. Review the migration and RLS policies.
6. Link the intended active project and deploy with `supabase db push`.
7. Never make remote schema changes directly in the Dashboard after migrations are adopted.

## Security requirements

- Enable RLS on every user-owned table exposed through the Data API.
- Explicitly grant only the required privileges to `authenticated`; do not grant user data access to `anon`.
- Bundle grants, RLS enablement, and policies in the same migration.
- Use owner policies such as `(select auth.uid()) = owner_id` and explicit `TO authenticated`.
- Index owner IDs and columns used in RLS predicates.
- Keep internal tables and security-definer helpers in non-exposed schemas.
- Never ship the service-role or secret key in the Flutter client.
- Use only the publishable key in the client; user JWTs are applied automatically by the Supabase client.

## Planned remote tables

- `profiles`
- `foods`
- `food_barcodes`
- `food_logs`
- `food_log_items`
- `nutrition_goals`
- `saved_meals`
- `saved_meal_items`

Logged item nutrient snapshots must be stored remotely as well as locally.
