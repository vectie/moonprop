---
moonbook_type: source
title: "Beijing New-Home Candidate Dataset"
summary: "The initial tables contain 23 rows across seven district sections and normalize"
review_status: pending-review
source_quality: provisional
tags: [source, evidence]
updated_at: 1790744842241
---

# Beijing New-Home Candidate Dataset

- Raw source: [canonical version 1.4.0 JSON](../../raw/domains/real-estate/beijing-new-homes/v1/data.json)
- Initial packet: [2026-08-08 candidate packet](../../raw/bootstrap/property-candidates-2026-08-08.md)
- Expansion packet: [2026-08-08 broader net-signing shortlist](../../raw/bootstrap/property-candidates-expansion-2026-08-08.md)
- Dossier format packet: [2026-08-08 long-form dossier reference](../../raw/bootstrap/property-dossier-reference-2026-08-08.md)
- Location packet: [Baidu POI verification](../../raw/domains/real-estate/beijing-new-homes/v1/baidu-poi-verification.json)
- UID coordinate packet: [Baidu UID coordinates](../../raw/domains/real-estate/beijing-new-homes/v1/baidu-uid-coordinates.json)
- Source type: user-provided market shortlist with external conflict screening

## Source identity

- Dataset ID: `moonprop.real-estate.beijing-new-homes`
- Version: `1.4.0`
- Snapshot date: `2026-08-08`
- Canonical record: `raw/domains/real-estate/beijing-new-homes/v1/data.json`
- Schema: `schemas/real-estate-project.v1.schema.json`
- SHA-256: `ffcac48684219633e2fe3a61dd938bd4bcef3006b92eb47476c9e6676921be2c`
- Review status: `attributed_claims_require_live_verification`

## Coverage and normalization

The initial tables contain 23 rows across seven district sections and normalize
to 22 unique projects because `北京润府` appears twice. The expansion packet
adds 12 unique candidates, bringing the canonical set to 34 projects across 11
districts. It also revises price/opening ranges for five existing candidates.
`京熙润府` was filed under 通州 in the expansion table but its same-name Baidu
POI is in 房山; the canonical entity is assigned to 房山区 and preserves both
source-section labels plus the conflict.

Every record stores the submitted price, area, total-price, launch, availability,
layout claims, developer brand attribution, and a non-duplicating display name.
Version 1.4 adds a structured dossier for every project: project facts, land and
planning, location and access, product and floorplans, timeline, observations,
risks, and explicit next checks. Unknown fields use `待补` or `待核`; they are not
silently inferred.
It also stores a verification status and note. Thirteen records
are partially verified, seven remain unverified, and fourteen carry an identified
conflict. “Partially verified” never means that a particular unit is currently
available.

## External screening

The correct live authority is the
[北京市住建委新建商品房项目查询](https://bjjs.zjw.beijing.gov.cn/eportal/ui?isTrue=1&pageId=307670),
which exposes project, permit, building, and legal unit-status information.
Company and developer disclosures were used to identify conflicts, including
the [中建集团 2023-03-18 栖海澐颂开盘记录](https://www.cscec.com/xwzx_new/zqydt_new/202303/3642350.html),
[中国金茂项目披露](https://www1.hkexnews.hk/listedco/listconews/sehk/2025/0325/2025032500308_c.pdf),
[保利发展项目披露](https://static.sse.com.cn/disclosure/bond/announcement/company/c/new/2026-03-24/244849_20260324_BI2E.pdf),
[中海企业发展披露](https://static.cninfo.com.cn/finalpage/2026-07-09/1225416916.PDF),
and [天恒置业评级报告](https://www.lhratings.com/reports/B1514-P71307-2023-GZ2026.pdf).

Commercial project pages were used only for screening and cross-checking. They
are not authoritative evidence of live inventory or a transaction price.

Developer names are presentation-level brand attributions assembled from the
submitted project names and developer/company disclosures. The display name
prefixes the developer only when that brand is not already present in the
marketing name. This does not establish the exact legal development entity
shown on a land, construction, or presale permit.

## Baidu location verification

Each candidate was searched in Baidu Maps on 2026-08-08. The selected result
name, displayed address, Baidu UID, result URL, and UID-result BD09MC coordinate
are preserved before conversion. Coordinates come from the selected result's
UID correction-link parameters, not the movable map-view center. The deterministic location tool converts
`BD09MC → BD-09 → GCJ-02 → WGS84` for Leaflet.

- 27 records match the project name exactly or after harmless name normalization;
- 2 records locate a marketing/sales center rather than a confirmed parcel;
- 5 records remain spatially ambiguous, including 北京润府、水岸壹号、京熙润府、
  龙樾海序 and 西红门橡树湾.

These checks materially improve map placement, but a POI is still not an
official parcel polygon, building footprint, gate, or cadastral record.

## Structural assessment

The deterministic tool confirms:

- 34 unique path-safe project IDs and 34 unique names;
- eleven normalized districts;
- valid, ordered numeric ranges;
- 34 checksum-bound Baidu POI-derived WGS84 coordinates within Beijing bounds;
- explicit POI match quality and address for every record;
- valid evidence-status values; and
- a developer attribution and non-duplicating display name for every project; and
- a checksum-bound browser projection.

All 34 projects intersect the default `100㎡ minimum / 1000万元 maximum` filter
at the project-range level. This does not establish that a single qualifying
unit exists.

## Limitations

- Prices, availability, sell-through rates, and layouts can expire immediately.
- First-opening and later-phase opening dates are mixed in the source.
- Five older projects were revised to older submitted opening dates; these are
  stored as later-source corrections but still require primary evidence.
- 朗月和风 supplies a 2026-06 land-acquisition date rather than a proved opening
  date and carries contradictory “待售/在售” wording; the app treats it as unopened.
- Glass colors encode the submitted opening year, not an independently proven
  first-opening date; future or explicitly unopened records use a separate color.
- Marketing names are not yet mapped to official project, permit, building, and
  unit identifiers.
- North-south ventilation requires floorplan and building-stack review.
- POI centers are suitable for visual orientation, but sales-center and
  ambiguous matches require review before distance scoring.
- The colored 180m map covers are visual search aids, not parcel boundaries.

## Derived material

- [Property candidate catalog](../entities/property/index.md)
- [Real-estate claim lifecycle](../concepts/real-estate-claim-lifecycle.md)
- [Cross-domain separation](../concepts/cross-domain-dataset-separation.md)
- [Claims register](../synthesis/claims.md)
- [Pending review](../reviews/pending.md)
