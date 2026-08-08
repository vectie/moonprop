---
moonbook_type: concept
title: "Domain Data Ownership"
summary: "MoonProp uses MoonBook as the system of record. Canonical domain data, versions,"
review_status: pending-review
source_quality: not-source
tags: [concept]
updated_at: 1786193812506
---

# Domain Data Ownership

MoonProp uses MoonBook as the system of record. Canonical domain data, versions,
schemas, provenance, review state, and maintained knowledge all live in the
book. This lets tools and applications be replaced without losing semantics.

MoonClaw is the bounded execution layer. It may validate, query, materialize, or
project data through declared tools, but execution receipts are not source data.

MoonDesk is the presentation and orchestration layer. A future MoonDesk pack can
launch the map and expose curated actions after the app/tool contract is stable.
It should reference verified outputs rather than becoming another canonical
database.

## Decision

The project is therefore a MoonBook with MoonClaw-enabled tools. A MoonDesk pack
is a downstream packaging step, not the primary architecture.

## Related

- [Cross-domain dataset separation](./cross-domain-dataset-separation.md)
- [Dataset source](../sources/beijing-sixth-ring-water-dataset.md)
