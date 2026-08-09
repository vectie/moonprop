---
moonbook_type: source
title: "Beijing Resale Community Build-Year Candidates"
summary: "A 115-community candidate set covers all 16 Beijing districts and applies only the inclusive 2016 building-completion threshold"
review_status: pending-review
source_quality: provisional
tags: [source, evidence, real-estate, resale]
updated_at: 1786255200000
---

# Beijing Resale Community Build-Year Candidates

- Raw source: [canonical version 1.2.0 JSON](../../raw/domains/real-estate/beijing-resale-communities/v1/data.json)
- Source scan: [2026-08-09 portal scan](../../raw/bootstrap/beijing-resale-community-source-scan-2026-08-09.md)
- Correction packet: [2026-08-09 Haidian audit](../../raw/bootstrap/beijing-resale-haidian-correction-2026-08-09.md)
- Expansion packet: [2026-08-09 citywide district audit](../../raw/bootstrap/beijing-resale-citywide-expansion-2026-08-09.md)
- Schema: [resale-community v1](../../schemas/real-estate-resale-community.v1.schema.json)
- Dataset ID: `moonprop.real-estate.beijing-resale-communities`

## Selection rule

Eligibility uses only the physical building completion year:

```text
building_completion_year >= 2016
```

The threshold is inclusive. Decoration, renovation, opening, handover,
listing, and property-certificate dates do not affect eligibility.

## Coverage

Version 1.2.0 contains 115 community or named-phase candidates across all 16
Beijing districts. Reported qualifying years span 2016 through 2023. It is a
district-complete indexed-source discovery set, not a complete census of
Beijing resale stock.

The initial citywide search contained zero Haidian records. A district-scoped
correction added 15 Haidian candidates. A second pass then applied the same
district and submarket search method across the whole municipality, adding 64
candidates and bringing the five previously empty districts into view. The map
still says coverage is partial rather than implying these 115 records are every
qualifying Beijing resale community.

Fifty-nine records are community candidates established by a qualifying-year
building observed in a resale index. Twenty-five communities mix older and
qualifying years.

## Mixed communities

Mixed communities preserve both sides of the threshold:

- `qualifying_completion_years` contains only 2016 or later;
- `excluded_completion_years` contains the older cohorts; and
- `qualifying_scope_note` states exactly which reported year cohorts are in scope.

The source pages did not map the reported year cohorts to building numbers.
Those 25 records therefore carry `mixed-years-building-map-unresolved` and
must not be treated as if every building in the community qualified.

## Evidence boundary

Anjuke community pages, 5i5j resale indexes, and one 楼盘网 community page are commercial discovery
sources. They are useful for generating the shortlist but are not official
construction archives. Version 1.2.0 does not contain individual houses,
prices, decoration details, or live sale status.

Before an individual unit is admitted later, MoonProp should match it to a
specific building whose completion year is one of the qualifying years in this
dataset. Mixed-year records need an exact building-number map first.

## Map projection

All 115 candidates carry a WGS84 orientation point and project to
`public/resaledata.json`. The map uses the earliest qualifying completion year
for color and a double ring for communities that also report pre-2016 cohorts.

Forty-eight points are address or named-community centers. The other 67 are
explicitly classified as nearby-address, road, related-place, landmark,
village, or submarket approximations. These points do not establish parcel,
entrance, building, or qualifying-cohort boundaries. The preserved match class
and evidence label live in `map-locations.json` and remain visible in the app.
