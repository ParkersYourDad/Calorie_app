# ADR 0006: Standalone Cupertino UI package

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

Flutter 3.50 formally deprecated the in-framework Cupertino and Material libraries in favor of separately versioned packages. Nourish uses a Cupertino-first visual system and explicitly excludes Material UI from product screens.

## Decision

- Use the official `cupertino_ui` package for all Cupertino widgets, icons, themes, and localizations.
- Do not add or import `material_ui` for product UI.
- Keep Flutter widgets/foundation imports separate from the Cupertino design package.
- Pin the app's minimum Flutter/Dart constraints to versions compatible with the standalone Cupertino package.

## Consequences

- Cupertino UI can be updated independently of the Flutter SDK.
- The app avoids deprecated framework imports and keeps the approved product design direction.
