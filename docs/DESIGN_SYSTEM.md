# Design System Direction

**Status:** Direction approved; detailed tokens and components to be validated with prototypes.

## Identity
Premium monochrome minimalism: confident typography, quiet surfaces, generous whitespace, rounded geometry, and restrained motion. The experience should feel tactile and calm, not clinical or sterile.

## Color
Use a semantic neutral palette for light and dark modes. Establish background, surface, elevated surface, primary text, secondary text, border, subtle divider, inverse, and semantic status tokens. Accent color is reserved for meaningful actions or status, not decoration. Never rely on color alone.

## Shape and spacing
Use a small consistent radius scale with rounded cards, controls, and sheets. Use a spacing scale based on 4pt increments. Avoid arbitrary per-widget values.

## Typography
Choose and test fonts that render Latin and Arabic cleanly. Define semantic styles, line heights, weights, numeral behavior, and fallback fonts. Verify Arabic shaping, mixed-direction text, and truncation.

## Motion
Use motion to communicate state transitions and direct attention. Respect reduced-motion settings. Avoid long, looping, or blocking animations. Measure performance on target devices.

## Components
Define buttons, fields, segmented controls, progress indicators, list rows, cards, sheets, dialogs, navigation, and feedback states with consistent interaction and accessibility behavior.

## Explicit exclusions
No Material Design visual language or Material UI components in product-facing screens. Avoid gratuitous gradients, glassmorphism, visual noise, and generic AI-generated layouts.
