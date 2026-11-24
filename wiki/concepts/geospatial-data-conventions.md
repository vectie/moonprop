---
moonbook_type: concept
title: "Geospatial Data Conventions"
summary: "MoonProp water data uses WGS84 decimal degrees in latitude, longitude` order."
review_status: pending-review
source_quality: not-source
tags: [concept]
updated_at: 1790744842241
---

# Geospatial Data Conventions

## Coordinates

MoonProp water data uses WGS84 decimal degrees in `[latitude, longitude]` order.
Line systems store one or more `paths`; lakes store one or more polygon rings in
`polys`. Every entity also has a label coordinate.

## Uncertainty

The `approx` field is part of the record and must not be discarded during
projection or analysis. Source and recharge marks may have an empty `loc` array;
that means location is not recorded, not `[0, 0]`. The `external` and `virt`
flags distinguish out-of-scope and illustrative positions.

## Application projection

`public/waterdata.json` is a generated application projection. Changes flow from
the versioned canonical file through `tools/water-data/run.sh sync-app`; edits
must not flow in the opposite direction.

## Real-estate implication

Later spatial joins must record the distance method, uncertainty policy, source
vintage, and coordinate system. Approximate water geometry must not silently
become a precise property-distance claim.
