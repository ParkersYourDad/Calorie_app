# AI Strategy

## Role
Gemini assists with food image understanding, nutrition-label extraction, voice-to-food parsing, and optional insights. It is not the source of truth for nutrient facts.

## Trust
AI output is a candidate estimate. User review and confirmation precede food-log creation. Preserve source, model identifier, prompt version, and uncertainty. Prefer catalog matches and verified label values over visual guesses. Portion uncertainty must be visible/editable. Low-confidence outputs fall back to manual entry.

## Server boundary
The app calls authenticated Supabase Edge Functions. Functions validate input, enforce quotas, call Gemini using server-held secrets, validate structured output, and return stable contracts.

## Evaluation
Build a representative set covering packaged foods, mixed dishes, regional cuisines, Arabic labels, scripts, portions, lighting, and ambiguous images. Track field accuracy, portion correction, acceptance, latency, cost, and failure rate.

## Open decisions
Model/version, prompt templates, JSON schema, confidence calibration, image retention, provider terms, and per-user budgets.
