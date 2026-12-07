# Core UX Specification — Home, Navigation, and Logging

**Status:** Phase 0 product/design requirement draft; pending product-owner approval  
**Platforms:** iOS and Android  
**Audience:** Global; English and Arabic; LTR and RTL  
**Visual direction:** Premium monochrome, rounded surfaces, restrained purposeful motion

This document records the agreed interaction direction. It is a specification only: it does not authorize feature implementation.

## 1. Global shell and layout

- The primary app shell has four destinations: Home, Progress, AI Coach, and Profile.
- A separate Fast Action FAB is available from the primary app shell.
- Use a floating, rounded navigation container with four equally weighted destinations. Each destination has an icon and a visible short label; selected state is unmistakable without depending on color alone.
- Keep content scrollable behind/above the floating navigation, with bottom content insets so controls and list items are never obscured.
- Navigation adapts to safe areas, keyboard presentation, compact devices, and accessibility text scaling.
- The navigation container follows the current layout direction (RTL/LTR). Destination order and alignment mirror with locale.
- The FAB is the deliberate exception: its physical anchor remains bottom-right in both LTR and RTL. Implement with physical right positioning, not direction-relative start/end alignment.
- Reserve sufficient space so the FAB never collides with the navigation container, home indicator, system gestures, or important content. Define and test its position across device sizes and orientations.
- On larger window sizes, reassess navigation ergonomics rather than blindly stretching a phone-sized floating bar.

## 2. Home header and weekly streak

- Header contains the Nourish wordmark/title at the leading side and a compact streak indicator with flame icon and current count at the trailing side. Header placement follows locale direction.
- Directly below is a horizontally arranged seven-day weekly streak/progress calendar.
- Each day is an interactive rounded marker with accessible text and a selected/today state. Tapping a day opens its daily summary or selects that date in the Home content.
- Distinguish states semantically: completed/goal achieved, in progress, no data/not started, and rest day where applicable. Use icon/shape/text in addition to color.
- Suggested palette mapping: green for completed, amber for in-progress, neutral monochrome for no data/not started, and a separate restrained treatment for rest days. Red is reserved for actual warnings, not ordinary missed goals.
- Do not calculate a streak solely from an arbitrary single metric. Define the qualifying behavior and grace/rest-day rules before implementation.
- Never shame users, imply moral failure, or make a missed day appear dangerous. Returning after a break should be welcoming.
- The calendar should be useful without color vision and accessible to screen readers.

## 3. Fast Action menu

Tapping the persistent FAB opens a compact action surface with a subtle dimmed scrim and four actions arranged in a two-column grid:
- Log Food
- Log Workout
- Activity
- Food Database

Requirements:
- The menu is dismissible by tapping the scrim, system back, or an explicit close affordance.
- Use clear labels and distinct but consistent line icons.
- Animate the menu and FAB as one coherent transition; respect reduced-motion settings.
- Preserve the user's current screen and scroll position when the menu is dismissed.
- Do not place actions underneath the FAB or floating navigation hit areas.

## 4. Log Food capture flow

The Log Food entry opens a dedicated camera-first capture screen:
- A large central camera preview with a clear rounded scan/capture frame and concise guidance.
- Four primary capture modes beneath the preview: Scan Food (photo analysis), Barcode, Food Label, and Gallery.
- Voice and Manual are secondary quick-entry controls placed at opposite lower corners.
- Camera, photo-library, and microphone permissions are requested only when the user invokes the relevant capability, with a useful manual/search fallback when permission is denied.
- The screen must handle camera unavailable, permission denied, low light, unreadable barcode/label, unsupported image, and network/provider failure states.
- AI/photo/OCR results are estimates or extracted candidates, not confirmed facts. Show the food identity, serving/portion, nutrients, provenance/confidence where appropriate, and editing affordances before saving.
- No AI-derived food log is persisted until the user explicitly confirms it.

## 5. Log Workout flow

The Log Workout entry opens a dedicated selection screen with four vertically stacked options:
1. Run
2. Weightlifting
3. Describe
4. Manual

### Run
- Collect duration and intensity, with distance, pace/speed, and other metrics optional when known or available.
- Avoid requiring advanced running metrics for a simple session.
- Estimate energy expenditure transparently; show assumptions and editable values where practical.

### Weightlifting
- Support exercise selection/entry, sets, repetitions, load/weight, and optional duration/rest.
- Keep a quick-log path for users who do not want to enter every set.
- Show the session summary before confirming.

### Describe
- User enters or dictates a natural-language description (for example, walking or running for a stated duration and pace).
- AI parses candidate activity type, duration, intensity, distance/pace when supplied, and estimated energy expenditure.
- Missing information is not silently invented. Ask only for information that materially changes the estimate, or present a clearly labeled range.
- User reviews and edits the parsed result before proceeding to the result screen.

### Manual
- User enters the activity and known values directly, including an optional user-provided calorie estimate.
- Clearly distinguish user-entered calories from app/AI estimates and imported device values.
- Validate units and ranges without blocking legitimate uncommon activities.

### Workout result screen
- All four workout paths converge on a consistent Result screen.
- Present activity type, duration, key metrics, energy estimate/value, and data source.
- Provide Edit and Log actions. Log is the explicit confirmation that persists the record.
- After confirmation, show a concise success state and a route to the saved activity detail/history.
- Prevent duplicate submissions on repeated taps, network retries, and back-navigation.

## 6. Activity and Food Database

- Activity opens the activity overview/logging destination; its exact content and relationship to workouts remain an open product decision.
- Food Database opens searchable food catalog and product records. Provider attribution, serving units, regional coverage, and not-found/manual fallback must be clear.
- Avoid implying catalog completeness when regional data is missing.

## 7. Visual and interaction language

- Rounded cards and containers are the primary grouping pattern, not a reason to put every item in a card.
- Use generous but efficient spacing, clear type hierarchy, monochrome surfaces, restrained shadows/borders, and high contrast.
- Use fluid motion for menu expansion, tab selection, progress feedback, and transitions; motion must be brief, purposeful, interruptible, and reduced-motion aware.
- Prefer direct manipulation and sensible defaults over multi-step forms.
- All touch targets, labels, focus states, semantics, and screen-reader order must work in both directions and both themes.
- No Material Design visual system or Material UI widgets for product-facing UI.

## 8. Open decisions before implementation

- Exact visual dimensions, FAB size/offset, nav width/height, and motion curves require device prototypes.
- Define what qualifies a day for streak completion and how rest days/grace periods work.
- Decide whether the weekly calendar tracks nutrition-goal completion, logging consistency, or a configurable habit; do not conflate these.
- Define the Activity destination scope and whether it overlaps with Log Workout.
- Define workout calorie estimation methodology and confidence presentation.
- Confirm whether the result screen is a shared activity detail or a confirmation preview followed by saved detail.
- Confirm exact RTL mirroring behavior for the top header; only the FAB physical-right anchor is explicitly invariant.
