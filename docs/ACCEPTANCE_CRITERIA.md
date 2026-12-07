# Phase 0 Acceptance Criteria

Phase 0 is complete only when the product owner has reviewed and approved the foundation.

## Repository and documentation
- [ ] Repository inspected and baseline status recorded.
- [ ] Product Constitution reviewed and approved.
- [ ] Product requirements and non-goals reviewed.
- [ ] Architecture and system boundaries approved.
- [ ] Design direction and Material exclusion documented.
- [ ] Core UX specification (Home, navigation, Fast Action, food/workout capture) reviewed.
- [ ] Engineering guidance and AGENTS.md in place.
- [ ] ADR process and initial decisions documented.
- [ ] Security, privacy, AI, testing, and Git workflows documented.
- [ ] Roadmap and unresolved questions reviewed.

## Core UX decisions
- [ ] Four primary destinations approved: Home, Progress, AI Coach, Profile.
- [ ] Floating rounded navigation behavior and locale mirroring approved.
- [ ] FAB physical bottom-right anchor in both LTR and RTL approved.
- [ ] FAB/nav/safe-area collision and content inset rules approved.
- [ ] Home header and weekly streak calendar behavior approved.
- [ ] Streak qualification, rest-day, and grace-period rules defined.
- [ ] Fast Action menu actions and two-column presentation approved.
- [ ] Food capture modes and Voice/Manual placement approved.
- [ ] Workout entry modes and shared result/confirmation flow approved.
- [ ] Activity destination scope clarified.

## Architecture decisions
- [ ] Feature-first structure and layer responsibilities approved.
- [ ] Riverpod/GoRouter handwritten approach approved.
- [ ] No codegen/Freezed/build_runner constraint recorded.
- [ ] Supabase trust boundaries and RLS requirements approved.
- [ ] Gemini secret isolation and Edge Function orchestration approved.
- [ ] Health platform integration boundaries approved.
- [ ] Offline and idempotency requirements approved.

## Product decisions still requiring explicit resolution
- [ ] Food catalog provider(s), licensing, and regional coverage.
- [ ] Nutrition goal methodology and safety language.
- [ ] Routine auto-log consent, timing, and undo policy.
- [ ] HealthKit/Health Connect data types and direction of sync.
- [ ] Data retention, export, and deletion policy.
- [ ] AI quality, latency, and cost budgets.
- [ ] Workout energy estimation methodology and uncertainty presentation.

## Phase 0 exit
No feature implementation begins until the product owner explicitly approves the foundation and the blocking open decisions are either resolved or assigned to a later milestone with accepted risk.
