# ADR 0001: Product platform and technical stack

- **Status:** Accepted in initial product brief
- **Decision:** Build native mobile apps for iOS and Android using Flutter/Dart, GoRouter, Riverpod, feature-first architecture, Supabase backend, and Gemini through server-side Edge Functions.
- **Constraints:** No web/desktop product, no code generation, no Freezed, no build_runner, and no Material UI design system/components for product-facing UI.
- **Consequences:** Native integrations may require Swift/Kotlin or maintained Flutter plugins. Check current compatibility and documentation before implementation.
