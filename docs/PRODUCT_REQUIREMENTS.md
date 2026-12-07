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
8. Navigate primary sections: use Home, Progress, AI Coach, and Profile through a floating rounded bottom navigation container.
9. Quick actions: open a persistent Fast Action menu to reach Log Food, Log Workout, Activity, or Food Database.
10. Log a workout: choose Run, Weightlifting, Describe, or Manual; review a common result screen; explicitly confirm before saving.

## Core Home experience
- Header places the app identity at the locale-leading edge and a flame/current-streak indicator at the trailing edge.
- A seven-day interactive weekly calendar sits beneath the header.
- Daily markers expose accessible states for achieved, in-progress, no data/not started, and rest day. Color is never the sole signal and ordinary incomplete days are not warning/red states.
- Streak qualification rules must be defined and must avoid shame or punitive loss mechanics.
- The Fast Action FAB remains physically anchored to the bottom-right in both LTR and RTL. All other layout elements adapt to locale direction.
- The four-destination floating navigation follows locale direction and reserves space for the fixed FAB.

## Functional domains
- Authentication and profile.
- Onboarding and goals.
- Home overview and nutrition diary.
- Floating primary navigation: Home, Progress, AI Coach, Profile.
- Fast Action menu: Log Food, Log Workout, Activity, Food Database.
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

## Food capture UX
- Log Food opens a camera-first capture surface with a central scan frame.
- Capture modes: Scan Food, Barcode, Food Label, Gallery.
- Voice and Manual are secondary controls at opposite lower corners.
- Permissions are contextual; denial/unavailability always has a usable fallback.
- AI results remain editable and require explicit user confirmation before persistence.

## Workout capture UX
- Log Workout presents Run, Weightlifting, Describe, and Manual as four vertically stacked choices.
- Run collects duration and intensity, with optional known distance/pace.
- Weightlifting supports exercises, sets, repetitions, load, and a quick-log path.
- Describe parses natural-language activity details with AI; missing facts are not invented.
- Manual supports direct entry and labels user-provided calorie values distinctly from estimates.
- All paths converge on a shared result screen with Edit and explicit Log confirmation.
- Repeated taps/retries must not create duplicate activity records.

## Cross-cutting requirements
- Every AI-derived food or workout result is reviewable and editable before logging.
- Nutrient and activity values carry units and provenance.
- Offline capture queues writes safely and reconciles conflicts.
- User data is isolated with backend authorization and RLS.
- Duplicate ingestion is prevented across retries and integrations.
- All key flows support English/Arabic and LTR/RTL.
- Permissions are requested contextually.
- Notifications are opt-in and configurable.
- Accessibility and reduced motion are supported.
- Floating controls respect safe areas and never obscure content or system gestures.

## Open product questions
- Initial supported food catalog providers and licensing.
- Supported barcode regions and fallback policy.
- Initial nutrition-goal methodology and disclaimers.
- Exact health data read/write matrix per platform.
- Routine auto-log defaults and undo window.
- AI model selection, evaluation set, and cost ceilings.
- Data retention and account deletion policy.
- Streak qualification, rest-day and grace-period rules.
- Activity destination scope versus workout logging.
- Workout energy-estimation methodology and confidence display.
