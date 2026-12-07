# Security and Privacy Baseline

- Nutrition, activity, fasting, and health-platform records are sensitive personal data.
- Collect only data needed for a stated feature.
- Never commit API keys, service-role keys, signing credentials, or production secrets.
- Gemini credentials live only in Supabase Edge Function secrets.
- Use RLS and least-privilege grants for user data.
- Validate authentication and ownership on every server-side operation.
- Apply Storage policies and short-lived signed URLs where appropriate.
- Do not trust client-supplied user IDs or editable user metadata for authorization.
- Avoid logging raw photos, audio, transcripts, or health records.
- Define retention, export, account deletion, and provider data-sharing policies before release.
- Request health permissions just in time, explain purpose, and support revocation.
- Review dependencies and platform permissions before production.
