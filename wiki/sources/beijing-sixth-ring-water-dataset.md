---
moonbook_type: source
title: "Beijing Sixth Ring Water Dataset"
summary: "The source models water systems and lakes within or adjoining Beijing's Sixth"
review_status: pending-review
source_quality: provisional
tags: [source, evidence]
updated_at: 1790744842241
---

# Beijing Sixth Ring Water Dataset

- Raw source: [canonical version 1.0.0 JSON](../../raw/domains/water/beijing-sixth-ring/v1/data.json)
- Source type: provisional

## Source identity

- Dataset ID: `moonprop.water.beijing-sixth-ring`
- Version: `1.0.0`
- Authority: user-provided MoonProp project data
- Preserved from: `public/waterdata.json`
- Canonical record: `raw/domains/water/beijing-sixth-ring/v1/data.json`
- Schema: `schemas/water-system.v1.schema.json`
- SHA-256: `347e52d3d1e33aad2b12e685e817477e20cb3f094be0bcacc3abbfef227efccb`
- Coordinate system: WGS84, stored as `[latitude, longitude]`
- Review status: `needs_source_level_review`

## Coverage

The source models water systems and lakes within or adjoining Beijing's Sixth
Ring Road. It contains 39 line-based systems and 16 polygon-based lakes, with
2,841 geometry points in total. Its graph records declared inflow relationships,
source and recharge marks, outflow text, descriptions, labels, notes, and an
approximation flag.

## Structural assessment

Local deterministic validation found:

- 55 unique, path-safe entity IDs;
- all inflow references resolve to an entity in the dataset;
- no cycles in the declared inflow graph;
- all geometry and label coordinates have two finite numbers;
- the canonical checksum matches its manifest; and
- the browser projection currently matches the canonical record.

## Provenance and limitations

The original project declares OpenStreetMap, government public information,
news reporting, and local gazetteer material as broad source classes. It does
not preserve claim-level URLs, publication dates, retrieval dates, or quotations.

Twenty-six entities are flagged approximate. Twelve source or recharge marks
have no coordinates. The material is an illustrative map dataset, not an
engineering or cadastral survey. These limitations must remain visible when the
water layer is used for future property recommendations.

## Derived material

- [Water entity catalog](../entities/water/index.md)
- [Water-network graph](../concepts/water-network-graph.md)
- [Geospatial conventions](../concepts/geospatial-data-conventions.md)
- [Claims register](../synthesis/claims.md)
- [Pending review](../reviews/pending.md)
