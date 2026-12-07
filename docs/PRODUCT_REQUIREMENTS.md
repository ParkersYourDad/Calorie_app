# Product Requirements (Foundation Draft)

**Status:** Draft for approval. Feature implementation is out of scope for Phase 0.

## Personas and jobs
- A person who wants to understand daily food intake without tedious data entry.
- A person who repeats meals and wants reliable shortcuts.
- A person who tracks hydration, movement, or fasting alongside nutrition.
- A person who uses Arabic or English and expects native-quality localization.

## Core journeys
1. Onboard: create account, choose language/units, provide relevant profile details, set or defer goals, and understand privacy/permissions.
2. Log food: choose capture method, inspect result, edit portions/nutrients, confirm, and see the diary update.
3. Repeat a meal: save meal or routine, choose schedule and automation level, review upcoming actions, pause/skip/edit/undo.
4. Log water: one-tap common serving, adjust amount, and see immediate progress.
5. Track activity: manually log or selectively import supported health records without duplicates.
6. Fast: configure schedule, start/end a session, view elapsed/remaining time, and manage reminders.
7. Review progress: see meaningful trends with context and no shame-based language.

## Functional domains
- Authentication and profile.
- Onboarding and goals.
- Daily overview and nutrition diary.
- Food catalog, barcode lookup, and search.
- Photo, label, gallery, and voice capture.
- Manual food entry and saved meals/recipes.
- Hydration.
- Exercise/activity.
- Intermittent fasting.
- Meal routines and automation.
- Insights and reports.
- Notifications.
- HealthKit and Health Connect integrations.
- Preferences, privacy, localization, and themes.

## Cross-cutting requirements
- Every AI-derived food result is reviewable and editable before logging.
- Nutrient values carry units and provenance.
- Offline capture queues writes safely and reconciles conflicts.
- User data is isolated with backend authorization and RLS.
- Duplicate ingestion is prevented across retries and integrations.
- All key flows support English/Arabic and LTR/RTL.
- Permissions are requested contextually.
- Notifications are opt-in and configurable.
- Accessibility and reduced motion are supported.

## Open product questions
- Initial supported food catalog providers and licensing.
- Supported barcode regions and fallback policy.
- Initial nutrition-goal methodology and disclaimers.
- Exact health data read/write matrix per platform.
- Routine auto-log defaults and undo window.
- AI model selection, evaluation set, and cost ceilings.
- Data retention and account deletion policy.
