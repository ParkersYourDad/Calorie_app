# Testing Strategy

## Client
- Unit: nutrient math, unit conversion, goal calculations, timezone boundaries, routine recurrence, idempotency.
- Widget: logging, editing, validation, empty/loading/error/offline states, themes, RTL, accessibility semantics.
- Integration: onboarding, auth, food log lifecycle, offline queue recovery, navigation, settings.

## Backend
- RLS tests for user isolation and role boundaries.
- Edge Function tests for auth, validation, rate limits, provider errors, invalid AI schemas, duplicate requests.
- Migration checks and security/performance advisor review.

## Platform
- iOS/Android permission flows, denied/revoked access, missing data, background limits, live experience behavior.
- Test timezone changes, daylight-saving transitions, locale changes, and reduced motion.

## Evidence
Record commands, environment, device/simulator, results, and exclusions. Never report unexecuted checks as passing.
