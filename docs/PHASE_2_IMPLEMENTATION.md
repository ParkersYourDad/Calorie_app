# Phase 2 — Nutrition MVP

**Status:** In progress  
**Branch:** `phase-2/nutrition-mvp`

## Scope

- Local SQLite domain store with explicit schema versioning and migrations.
- Manual Dart entities and JSON/SQLite mapping; no code generation.
- Food catalog cache and user-created foods.
- Manual food entry with serving size and calories/macros/nutrients.
- Food logging by meal and local calendar day.
- Daily nutrition summary: energy, protein, carbohydrates, fat, fiber, sugar, and sodium.
- Editable nutrition goals.
- Home dashboard backed by the local repository.
- Offline-first persistence; records remain marked local-only until the remote schema and sync coordinator are deployed. The encrypted Phase 1 queue is reserved for pending remote writes.

## Implemented in this branch

- [x] Versioned SQLite schema, foreign keys, indexes, and local database provider.
- [x] Handwritten Food, FoodLog, NutritionFacts, NutritionGoal, and NutritionSummary entities.
- [x] Owner-scoped food search, custom food creation, and catalog insertion boundary.
- [x] Transactional meal logging with immutable per-serving nutrient snapshots.
- [x] Daily totals for calories, protein, carbohydrates, fat, fiber, sugar, and sodium.
- [x] Nutrition goal editing and a dashboard backed by local data.
- [x] Interactive week-day selection, meal item quantity editing, and item deletion.
- [x] Arabic/English strings and a local-preview mode without a configured Supabase project.
- [x] SQLite FFI repository tests authored; execution is pending CI.

## Data-provider decision gate

See [Food Data Provider Evaluation](FOOD_DATA_PROVIDER_EVALUATION.md) and [ADR 0010](ADR/0010-provider-neutral-food-catalog.md). FatSecret Premier is the preferred regional candidate pending written pricing and data-rights approval; USDA FoodData Central is the CC0 generic-food fallback. Open Food Facts is not merged into the proprietary catalog without an explicit ODbL share-alike decision.

## Explicitly deferred

- AI photo, barcode, label OCR, and voice capture (Phase 3).
- Workout, hydration, fasting, routines, and notifications (Phase 4).
- HealthKit and Health Connect (Phase 5).
- External food-data provider selection and production catalog ingestion pending licensing review.
- Live Supabase deployment and remote sync validation while the connected Supabase project is paused.

## Acceptance gates

- [ ] Database creates and upgrades successfully from a clean install.
- [x] Food and food-log repositories enforce owner scoping.
- [x] Food-log writes and item writes are transactional.
- [x] Historical nutrition snapshots remain stable when catalog foods are edited.
- [x] Daily totals are covered by repository assertions for calories and all tracked nutrients.
- [x] Manual food creation, search, log, quantity edit, and item delete flows are implemented.
- [ ] English/Arabic and RTL/LTR layouts are verified.
- [ ] Unit and repository tests pass in CI; widget and device QA remain outstanding.
- [ ] Remote schema migrations are generated with the Supabase CLI, reviewed, and applied only after the project is active.
