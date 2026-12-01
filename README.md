# LWC Components

![Salesforce DX](https://img.shields.io/badge/Salesforce%20DX-00A1E0?logo=salesforce&logoColor=white) ![LWC](https://img.shields.io/badge/Lightning%20Web%20Components-0176D3) ![Apex](https://img.shields.io/badge/Apex-0176D3) ![Tests: 2 classes, 3 methods](https://img.shields.io/badge/tests-2%20classes%20%7C%203%20methods-success)

[![Deploy to Salesforce](https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png)](https://githubsfdeploy.herokuapp.com/?owner=abhikoduru1134-web&repo=lwc-components)

Lightning Web Components with Apex services: duplicate detection on Lead/Account, a Lightning Data Service record banner, and a Quote metrics panel. Sample data is included so everything runs in a scratch org.

## Problem
Reps create duplicate Leads/Accounts because nothing warns them at entry time; record pages don't surface "act now" context; proposal managers can't sanity-check quote estimates without opening spreadsheets. Each component solves one of those at the point of work — on the record page, without blocking the user.

## Architecture
- **duplicateDetector** (LWC) + **DuplicateMatchingService** (Apex, cacheable) — on Lead record load, queries candidate Leads/Accounts by normalized company name, address tokens, and generic External ID, scores matches, renders "possible duplicates" without preventing save.
- **recordBanner** (LWC, Lightning Data Service) — `wire(getRecord)` evaluates field criteria client-side and shows a contextual banner (e.g., stale, high-value, missing data). No Apex needed for display logic.
- **quoteMetrics** (LWC) + **QuoteMetricsService** (Apex) — aggregates quote inputs (sites, visits, duration, enrolled count) into projected metrics for pre-approval validation.

```
force-app/main/default/
  classes/  DuplicateMatchingService, QuoteMetricsService (+ tests)
  lwc/
    duplicateDetector/  Lead record page component
    recordBanner/       Generic LDS banner (configurable via properties)
    quoteMetrics/       Quote record page metrics panel
```

```mermaid
flowchart TD
    A[duplicateDetector LWC] --> B[DuplicateMatchingService]
    B --> C[Lead and Account candidates]
    D[recordBanner LWC] --> E[getRecord wire]
    F[quoteMetrics LWC] --> G[QuoteMetricsService]
    G --> H[Quote inputs and totals]
```

## Decisions
- **Warn, don't block:** duplicate detection surfaces likely matches but never prevents Lead creation — hard blocks create workarounds and shadow spreadsheets.
- **Scoring in Apex, rendering in LWC:** matching logic (normalization, token overlap, exact-ID boost) stays server-side where it can be bulk-tested; the component only presents ranked results.
- **LDS before Apex for banners:** if the data is already on the record, `getRecord` avoids a server round-trip and respects FLS automatically.
- **Generic External ID:** production matching used industry identifiers; this version uses a single generic `External_Id__c`-style field so the pattern transfers to any vertical.

## How to deploy
```bash
sf project deploy start --source-dir force-app --target-org <your-sandbox>
# Add components to Lightning record pages via Lightning App Builder:
#  duplicateDetector -> Lead record page; recordBanner -> Lead/Opportunity; quoteMetrics -> Quote record page.
# Map External_Id__c to your org's external identifier field (see DuplicateMatchingService).
```

## Test notes
- Apex: `sf apex run test --target-org <your-sandbox>` — matching/scoring and metrics math are covered with sample records.
- LWC Jest (structure included, run locally): `npm install` in an SFDX project with `sfdx-lwc-jest`, then `npm run test:unit`. Each component ships with a `__tests__` placeholder spec describing render + wire-mock cases to implement (see component folders). Jest specs are included as structure — add `sfdx-lwc-jest` locally to run them; no Node project is bundled here.

