# Food Data Provider Evaluation

**Research date:** 2026-12-07  
**Decision status:** Provider not yet contracted or integrated.

## Executive recommendation

Use FatSecret Platform Premier as the preferred commercial candidate for the global and regional catalog, subject to a written quote, Egypt-region availability confirmation, permitted caching/storage terms, attribution requirements, and data export/termination terms.

Keep USDA FoodData Central as the open generic-food fallback for ingredients and reference foods. Treat Open Food Facts as a separate optional source, not as a merged source for a proprietary catalog, unless the product explicitly accepts ODbL share-alike obligations.

All provider calls must run server-side through Supabase Edge Functions. Never ship provider credentials in Flutter.

## Comparison

| Provider | Strengths | Constraints | Fit |
|---|---|---|---|
| FatSecret Platform Premier | 62+ country datasets, 26 languages, regional localization including Egypt (EG) and Arabic, generic/branded/restaurant foods, barcode coverage, daily updates | Commercial pricing is market-based and not publicly quoted; Premier regional access and storage rights require written confirmation | Best candidate for a global + Egypt launch |
| USDA FoodData Central | CC0 public-domain data, useful generic and reference foods, documented search/detail API | Primarily US-oriented; API key and rate limits; limited regional branded/Egyptian coverage | Strong low-risk generic-food fallback |
| Open Food Facts | Large open product database, barcode/product metadata, community contribution | ODbL database share-alike; API docs limit search to 10 requests/minute/IP and explicitly warn against search-as-you-type; completeness/accuracy varies by product | Useful as a separately attributed source, but not a default merged catalog |

## Licensing and operational notes

### FatSecret

- Official platform information advertises more than 62 localized country datasets and 26 languages.
- Localization documentation lists Egypt (EG) with Arabic as the default language.
- The Basic and Premier Free tiers are US-only. Regional datasets require a paid Premier agreement; pricing is based on markets.
- Terms require attribution for Basic and Premier Free. Premier Business may be white-label, but exact data storage and caching rights must be confirmed in the contract.
- Do not cache data indefinitely unless the agreement explicitly permits it.

Official references:
- https://platform.fatsecret.com/platform-api
- https://platform.fatsecret.com/api-editions
- https://platform.fatsecret.com/docs/guides/localization
- https://platform.fatsecret.com/terms

### USDA FoodData Central

- FDC data are public domain under CC0 1.0; attribution is requested.
- API supports search and food-detail endpoints.
- Keep the API key server-side and monitor rate limits.

Official references:
- https://fdc.nal.usda.gov/api-guide/
- https://fdc.nal.usda.gov/

### Open Food Facts

- The database is under ODbL; individual contents use DbCL, and product images may use CC BY-SA.
- The project states that combining OFF data with other databases can make the resulting database subject to share-alike obligations.
- Search API guidance currently limits search to 10 requests/minute/IP and warns against using it for typeahead.
- Product data are community contributed and may be incomplete or inaccurate.

Official references:
- https://openfoodfacts.github.io/documentation/docs/Product-Opener/api/
- https://openfoodfacts.github.io/documentation/docs/Product-Opener/api/tutorials/license-be-legal-side/

## Proposed data architecture

1. Keep a provider-neutral food entity with immutable source ID, provider name, license code, attribution text, source URL, and last-verified timestamp.
2. Call each provider only from a trusted Edge Function.
3. Cache provider records only within the provider's contractual/license rules.
4. Keep ODbL-derived data logically separate from proprietary or CC0 catalog partitions unless legal review approves a combined open database.
5. Add user-created foods as a distinct source with explicit user ownership.
6. Preserve nutrient snapshots on food-log items so historical logs are independent of future provider updates.
7. Normalize energy to kcal, macronutrients/fiber/sugar to grams, and sodium to milligrams.

## Approval gates before integration

- Obtain a FatSecret Premier quote for Egypt and the first planned launch markets.
- Confirm region-specific branded-food coverage for Egypt and Arabic language behavior with sample searches.
- Confirm storage, caching, attribution, and contract termination/export rights in writing.
- Decide whether the app's catalog may contain ODbL share-alike partitions.
- Approve the provider and budget before creating provider credentials or enabling billable access.

No account has been created and no provider API has been called.
