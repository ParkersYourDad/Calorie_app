# Routing Rules

- Use GoRouter with a centralized, typed-by-convention route map.
- Keep route names and paths stable and documented.
- Separate authenticated and unauthenticated navigation states.
- Redirects must be deterministic and must not create redirect loops.
- Pass identifiers or small immutable route arguments, not entire mutable domain objects.
- Support deep links only where a defined user journey requires them.
- Test auth redirects, unknown routes, nested navigation, and restored sessions.
