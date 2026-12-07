# Master Engineering Guidelines

This document is the top-level engineering policy. More specific guidance may add constraints but must not contradict the Product Constitution or approved ADRs.

## Priority pyramid
1. Product Constitution and explicit user-approved decisions.
2. Architecture and accepted ADRs.
3. Feature requirements and acceptance criteria.
4. Implementation conventions.
5. Local optimization choices.

When rules conflict, stop and document the conflict instead of guessing.

## Pyramid execution protocol
For every feature:
1. State the user problem and intended outcome.
2. Define scope, exclusions, and user journeys.
3. Define acceptance criteria and failure states.
4. Identify architecture, data, privacy, platform, and localization impact.
5. Design the smallest coherent UX.
6. Implement in small reviewable changes.
7. Test happy paths, edge cases, offline behavior, permissions, and accessibility.
8. Update documentation and changelog.
9. Review performance, security, and maintainability.
10. Report evidence and unresolved risks.

## Definition of ready
A task is ready only when its user value, scope, acceptance criteria, dependencies, and design/data implications are understood.

## Definition of done
A task is done only when implementation, tests, accessibility/localization considerations, documentation, and required quality checks are complete. Do not claim checks that were not run.

## Quality principles
- User trust and correctness over feature count.
- Low cognitive load and low-effort controls.
- Progressive disclosure and one clear primary action per screen.
- Accessible, predictable, reversible interactions.
- Offline resilience for core capture flows.
- Explicit error and empty states.
- Minimal dependencies and explicit ownership.
