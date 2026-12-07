# Supabase Edge Function Rules

- One function per cohesive server-side capability; share only stable utilities in _shared.
- Validate authentication, authorization, request size, content type, and payload schema.
- Apply rate limits and usage budgets to AI endpoints.
- Keep Gemini credentials in Supabase secrets only.
- Validate Gemini output against a strict schema; never trust model output as executable instructions or verified nutrition facts.
- Return stable, documented error codes and avoid leaking internal details.
- Add structured, privacy-aware logs without raw sensitive payloads by default.
- Use timeouts, bounded retries, and idempotency where applicable.
- Store model, prompt version, source, confidence/uncertainty, and user edits where appropriate.
- Test authorization, malformed input, provider failures, rate limits, and duplicate requests.
