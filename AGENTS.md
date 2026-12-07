# Agent and contributor instructions

These rules apply to every change in this repository.

## Read first
1. README.md
2. docs/PRODUCT_CONSTITUTION.md
3. docs/ARCHITECTURE.md
4. The relevant feature specification and guidance files.

## Product boundaries
- Ship native mobile experiences for iOS and Android only. Do not add web or desktop targets.
- The audience is global; English and Arabic are first-class languages.
- Support correct RTL/LTR layouts, localized numbers, dates, units, and plural forms.
- Use a premium monochrome visual language: restrained contrast, generous whitespace, rounded geometry, and purposeful motion.
- Do not use Material Design as the product design system or Material UI components for product-facing screens.
- Keep interactions low-effort and cognitively light. AI must never obscure user control.

## Technical constraints
- Flutter + Dart, GoRouter, Riverpod, feature-first architecture.
- Supabase is the backend. Gemini is called only from authenticated/validated server-side Edge Functions.
- No code generation, Freezed, build_runner, Injectable, or generated Riverpod providers.
- Use handwritten Dart models and explicit serialization.
- Keep feature code within its feature boundary. Shared code must be genuinely reusable.
- Prefer simple, explicit abstractions over speculative frameworks.

## Safety, privacy, and correctness
- Treat nutrition estimates as estimates. Preserve provenance and uncertainty; allow user review/edit before logging AI-derived food.
- Never expose Gemini keys, Supabase service-role keys, or other secrets in client code or commits.
- Apply RLS to exposed user-data tables and test cross-user isolation.
- Avoid duplicate logs during retries, routine execution, and health sync.
- Do not make medical claims or prescribe unsafe weight-loss behavior.
- Request platform health permissions contextually and only for necessary data types.

## Required workflow
1. Inspect existing code and docs before editing.
2. Read the relevant guidance and ADRs.
3. Write/update requirements and acceptance criteria before implementation.
4. Keep changes scoped and incremental.
5. Add or update tests for behavior and regressions.
6. Run formatting, static analysis, tests, and security checks appropriate to the change.
7. Update docs and CHANGELOG.md when behavior, architecture, or setup changes.
8. Summarize decisions, files changed, checks run, and known gaps in the PR.

## Do not
- Start feature implementation during Phase 0.
- silently change approved product decisions.
- introduce dependencies without documenting why and checking maintenance/licensing.
- add decorative animations that harm performance, accessibility, or clarity.
- infer food quantities or nutrition values as verified facts.
