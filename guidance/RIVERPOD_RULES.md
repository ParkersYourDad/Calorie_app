# Riverpod Rules

- Use Riverpod with handwritten providers; no annotations or code generation.
- Keep providers close to the feature or dependency they own.
- Separate immutable state from side effects.
- Use AsyncValue or an explicit result model consistently for async state.
- Avoid global mutable singletons and provider-to-provider hidden coupling.
- Dispose controllers, subscriptions, timers, and streams correctly.
- Keep provider overrides available for deterministic tests.
- Do not put navigation or widget concerns inside repositories.
