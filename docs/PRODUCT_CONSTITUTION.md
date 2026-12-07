# Nourish Product Constitution

**Status:** Proposed foundation, awaiting product-owner approval  
**Audience:** Global  
**Platforms:** iOS and Android only

## Purpose
Make everyday nutrition and wellbeing tracking feel effortless, understandable, trustworthy, and sustainable.

## Product promise
Capture food, hydration, movement, and fasting with minimal friction; turn the resulting information into useful, calm feedback without overwhelming or judging the user.

## Approved decisions
- Flutter and Dart client.
- GoRouter and Riverpod.
- Feature-first architecture.
- Supabase backend and Gemini AI through server-side Edge Functions.
- No code generation, Freezed, or build_runner.
- No Material Design UI system or Material UI components for product screens.
- English and Arabic from the beginning, with complete RTL/LTR support.
- Global audience.
- Premium monochrome visual identity.
- Hybrid global and regional food data strategy.
- Native mobile only; no web or desktop product.

## Experience principles
1. Low cognitive load.
2. Low-effort controls.
3. One clear primary action per surface.
4. Progressive disclosure.
5. Calm, legible, accessible UI.
6. Fluid but purposeful motion.
7. User control over AI and automation.
8. Reliable core logging, including offline capture.
9. Privacy and transparency by default.
10. Sustainable, non-shaming engagement.

## Scope domains
Nutrition (energy, carbohydrate, protein, fat, sugar, sodium, fiber), food capture, saved meals, hydration, activity/exercise, intermittent fasting, routines, insights, notifications, and optional health-platform integrations.

## Trust boundaries
AI outputs are estimates unless confirmed by a trusted data source. Users can review and edit AI-derived records. Health data access is permissioned, granular, and revocable. Automated logs are explicit, labeled, idempotent, and reversible.

## Non-goals
- Social feed or competitive calorie leaderboards in the initial product.
- Medical diagnosis, treatment, or prescriptive clinical advice.
- Web or desktop application.
- Unreviewed automatic food recognition writes.
- Engagement mechanics that shame users or reward unsafe restriction.
