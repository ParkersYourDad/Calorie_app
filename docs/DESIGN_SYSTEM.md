# Design System Direction

**Status:** Direction approved; detailed tokens and components to be validated with prototypes.

## Identity
Premium monochrome minimalism: confident typography, quiet surfaces, generous whitespace, rounded geometry, and restrained motion. The experience should feel tactile and calm, not clinical or sterile.

## Color
Use a semantic neutral palette for light and dark modes. Establish background, surface, elevated surface, primary text, secondary text, border, subtle divider, inverse, and semantic status tokens. Accent color is reserved for meaningful actions or status, not decoration. Never rely on color alone.

For weekly progress states, use green for achieved, amber for in-progress, neutral monochrome for no data/not started, and a distinct non-alarm treatment for rest days. Reserve red for genuine warnings or destructive actions, never as a judgement for an incomplete day.

## Shape and spacing
Use a small consistent radius scale with rounded cards, controls, and sheets. Use a spacing scale based on 4pt increments. Avoid arbitrary per-widget values. Floating navigation and action surfaces use rounded containers with clear separation from scrolling content.

## Typography
Choose and test fonts that render Latin and Arabic cleanly. Define semantic styles, line heights, weights, numeral behavior, and fallback fonts. Verify Arabic shaping, mixed-direction text, and truncation.

## Motion
Use motion to communicate state transitions and direct attention. Respect reduced-motion settings. Avoid long, looping, or blocking animations. Measure performance on target devices. The Fast Action menu should transition with a subtle scrim and a coordinated, reversible expansion. Navigation selection and weekly day selection should provide clear, restrained feedback.

## Navigation and positioning
- Four labeled primary destinations: Home, Progress, AI Coach, Profile.
- Floating rounded navigation container follows locale direction.
- Fast Action FAB is physically fixed to bottom-right in both LTR and RTL; do not position it using direction-relative start/end.
- Respect safe areas, system gesture regions, keyboard insets, and content scroll insets.
- Reserve a dedicated hit area and visual gap between FAB and navigation; no overlap.
- Adapt navigation layout for larger windows and accessibility text sizes.

## Components
Define buttons, fields, segmented controls, progress indicators, list rows, cards, sheets, dialogs, navigation, and feedback states with consistent interaction and accessibility behavior. Include camera preview/scan frame, capture-mode selectors, streak day markers, action-menu tiles, and workout result summary as reusable patterns where appropriate.

## Explicit exclusions
No Material Design visual language or Material UI components in product-facing screens. Avoid gratuitous gradients, glassmorphism, visual noise, and generic AI-generated layouts.
