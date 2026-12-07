# ADR 0010: Provider-neutral food catalog and licensing boundaries

- **Status:** Proposed
- **Date:** 2026-12-07

## Context

Nourish targets a global audience and requires local food coverage. Food providers differ materially in regional coverage, caching rights, API limits, and database licenses.

## Decision

- Use a provider-neutral food entity and repository boundary.
- Preserve provider identity, immutable external ID, license code, attribution, source URL, and verification timestamp for every catalog record.
- Call external food providers only through trusted server-side Edge Functions.
- Do not merge Open Food Facts ODbL data into a proprietary or mixed-license catalog without a deliberate legal decision and share-alike plan.
- Keep user-created foods separate from provider-sourced records.
- Preserve a complete nutrition snapshot on every logged item.
- Evaluate FatSecret Premier as the preferred regional candidate because its localization guide lists Egypt (EG) with Arabic; obtain a written quote and storage/caching terms before integration.
- Use USDA FoodData Central CC0 data as a possible generic-food fallback.
- Do not create provider credentials, enable paid tiers, or deploy integrations until the product owner approves the provider and budget.

## Consequences

- Phase 2 can ship manual food creation and local logging without a provider contract.
- The food database adapter can be added without changing the log-item model.
- Provider licensing is recorded with the data, not assumed from the API response.
- Provider selection remains an explicit product and budget gate.
