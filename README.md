# LWC Components

Sanitized Lightning Web Components with Apex services: duplicate detection on Lead/Account, a Lightning Data Service record banner, and a CPQ Quote metrics panel. All matching data and metrics are synthetic. No client code or org data is included.

## Problem
Reps create duplicate Leads/Accounts because nothing warns them at entry time; record pages don't surface "act now" context; proposal managers can't sanity-check quote estimates without opening spreadsheets. Each component solves one of those at the point of work — on the record page, without blocking the user.

## Architecture
- **duplicateDetector** (LWC) + **DuplicateMatchingService** (Apex, cacheable) — on Lead record load, queries candidate Leads/Accounts by normalized company name, address tokens, and generic External ID, scores matches, renders "possible duplicates" without preventing save.
- **recordBanner** (LWC, Lightning Data Service) — `wire(getRecord)` evaluates field criteria client-side and shows a contextual banner (e.g., stale, high-value, missing data). No Apex needed for display logic.
- **quoteMetrics** (LWC) + **QuoteMetricsService** (Apex) — aggregates synthetic quote inputs (sites, visits, duration, enrolled count) into projected metrics for pre-approval validation.

```
force-app/main/default/
  classes/  DuplicateMatchingService, QuoteMetricsService (+ tests)
  lwc/
    duplicateDetector/  Lead record page component
    recordBanner/       Generic LDS banner (configurable via properties)
    quoteMetrics/       Quote record page metrics panel
```

## Decisions
- **Warn, don't block:** duplicate detection surfaces likely matches but never prevents Lead creation — hard blocks create workarounds and shadow spreadsheets.
- **Scoring in Apex, rendering in LWC:** matching logic (normalization, token overlap, exact-ID boost) stays server-side where it can be bulk-tested; the component only presents ranked results.
- **LDS before Apex for banners:** if the data is already on the record, `getRecord` avoids a server round-trip and respects FLS automatically.
- **Generic External ID:** production matching used industry identifiers; this portfolio version uses a single generic `External_Id__c`-style field so the pattern transfers to any vertical.

## How to deploy
```bash
sf project deploy start --source-dir force-app --target-org <your-sandbox>
# Add components to Lightning record pages via Lightning App Builder:
#  duplicateDetector -> Lead record page; recordBanner -> Lead/Opportunity; quoteMetrics -> Quote record page.
# Map External_Id__c to your org's external identifier field (see DuplicateMatchingService).
```

## Test notes
- Apex: `sf apex run test --target-org <your-sandbox>` — matching/scoring and metrics math are covered with synthetic records.
- LWC Jest (structure included, run locally): `npm install` in an SFDX project with `sfdx-lwc-jest`, then `npm run test:unit`. Each component ships with a `__tests__` placeholder spec describing render + wire-mock cases to implement (see component folders). Jest is not run in this local portfolio build — no Node project is bundled.

## Resume patterns shown (genericized)
Duplicate-detection LWC with Apex matching (fuzzy name, address, external ID) · LDS contextual banner on Lead/Opportunity · CPQ Quote metrics panel (enrolled/sites/visits/cost projections). Industry identifiers and clinical terms have been genericized; metrics are synthetic.
