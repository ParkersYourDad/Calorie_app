# Nutrition Data Model

## Principles

- Food catalog records and logged food items are separate.
- A log item stores a complete nutrient snapshot; catalog edits never rewrite history.
- All user-owned rows carry an owner ID and are filtered by it in every repository method.
- Nutrient values use canonical units: energy in kcal, macros/fiber/sugar in grams, sodium in milligrams.
- Serving quantity is a multiplier of a clearly described serving.
- Timestamps are UTC; daily grouping uses the local date captured when the entry is created.

## Core entities

### Food

- ID
- Owner ID (null for shared catalog entries)
- Source and source record ID
- Barcode (optional)
- English name, Arabic name (optional), brand (optional)
- Serving description and serving weight in grams
- Calories (kcal)
- Protein, carbohydrate, fat, fiber, sugar (g)
- Sodium (mg)
- Created/updated timestamps
- User-created flag and license/provenance metadata

### Food log

- ID and owner ID
- Meal type: breakfast, lunch, dinner, or snack
- Consumed-at UTC timestamp
- Local calendar date and timezone offset at capture
- Optional note
- Created/updated timestamps

### Food log item

- ID, owner ID, parent log ID
- Optional catalog food ID
- Food name, brand, source, and external ID snapshots
- Serving description and serving grams
- Quantity multiplier
- Per-serving nutrient snapshots: kcal, protein, carbohydrate, fat, fiber, sugar, sodium
- Created timestamp

### Nutrition goal

- Owner ID
- Optional daily targets for calories, protein, carbohydrate, fat, fiber, sugar, and sodium
- Updated timestamp

## Calculation rules

For each item:

`item nutrient total = per-serving nutrient snapshot × quantity`

Daily totals are the sum of item totals for food logs whose captured local date matches the selected date and whose owner ID matches the active account.

Do not infer missing nutrient values as zero when the source explicitly marks them unknown. The model must preserve null/unknown separately from a measured zero.
