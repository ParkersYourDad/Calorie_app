# Flutter Rules

- Target iOS and Android only; do not add web/desktop support.
- Keep app startup, dependency setup, routing, and feature modules separate.
- Use feature-first organization with presentation, application, domain, and data responsibilities where justified.
- Build product UI from custom design-system primitives; do not use Material UI components for product screens.
- Respect safe areas, keyboard insets, system text scaling, reduced motion, and platform navigation expectations.
- Keep widgets small and focused; extract only meaningful reusable components.
- Avoid business logic in build methods.
- Handle loading, empty, error, offline, and permission-denied states explicitly.
- Use semantic labels and accessible hit targets.
- Profile expensive animations and image processing on representative devices.
