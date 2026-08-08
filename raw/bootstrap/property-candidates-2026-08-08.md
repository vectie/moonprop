# Beijing new-home candidate packet — 2026-08-08

## Provenance

- Source type: user-provided structured shortlist in the active Codex task.
- Received: 2026-08-08, Asia/Shanghai.
- Claimed scope: Beijing projects launched in 2024—2026, still selling, with
  units above 100㎡ and a total price at or below 1000万元.
- External screening: Beijing Municipal Housing and Urban-Rural Development
  Commission project-query entry, developer/company disclosures, and dated
  property portal project pages inspected on 2026-08-08.

## Synopsis

The source contains 23 table rows representing 22 unique named projects across
seven normalized districts. `北京润府` appears twice and is normalized to one
project in 通州区. Values are preserved as dated claims, not live inventory.

## Evidence

- Every unique submitted project is preserved in the canonical property domain.
- The source mixes project first-opening dates with later-phase opening dates.
- `栖海澐颂` has a developer-reported March 2023 opening, conflicting with 2024.
- `紫金书院` has a reported August 2022 first opening, conflicting with 2024.
- `嘉棠璟樾` has a reported March 2026 opening, conflicting with 2025.
- `北京国贤府` appears to have a 2023 first opening and a 2025 second phase.
- `越秀·星樾` has 2023 permits and a 2025 later opening record.
- `水岸壹号` is described by company material as an earlier-opening project.
- Market status, per-unit price, orientation, and remaining inventory require
  project/permit/building-level confirmation immediately before use.
- Coordinates in v1 are submarket centroids and cannot support distance scoring.

## Entities

- 22 unique new-home projects
- 7 Beijing districts
- 19 named submarkets after normalization

## Concepts

- attributed market claims
- project versus sales-phase launch dates
- live inventory expiry
- eligibility by range intersection
- map-location precision

## Open questions

- Which official project/permit identifiers map to each marketing name?
- Which exact units remain legally saleable today?
- Which floorplans and building stacks satisfy north-south ventilation claims?
- What is the verified point geometry for each sales office or parcel?
- What refresh cadence should expire prices and availability?

## Suggested durable pages

- `wiki/sources/beijing-new-home-candidate-dataset.md`
- `wiki/entities/property/index.md`
- `wiki/concepts/real-estate-claim-lifecycle.md`
- `wiki/reviews/pending.md`
