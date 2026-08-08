---
moonbook_type: concept
title: "Real-Estate Claim Lifecycle"
summary: "A property name is not a live listing. MoonProp keeps four evidence levels"
review_status: pending-review
source_quality: not-source
tags: [concept]
updated_at: 1786193812506
---

# Real-Estate Claim Lifecycle

A property name is not a live listing. MoonProp keeps four evidence levels
separate:

1. **Submitted candidate** — a named project with attributed range claims.
2. **Project verified** — marketing name mapped to an official project identity.
3. **Building verified** — permit, building, product, and delivery claims checked.
4. **Unit verified** — a specific legal unit is currently saleable at a checked
   price with known orientation and contract terms.

Version 1.4.0 contains level-one records with partial level-two screening. Its
filters use range intersection: a project with some area above 100㎡ and some
total price below 1000万元 remains a candidate. That operation must not be
described as proving one unit satisfies both conditions.

Availability, price, discount, sell-through, and remaining-floor claims need an
expiry timestamp. Before a recommendation run, the project must be refreshed
against the Beijing housing registry and the result should cite dataset,
algorithm, and verification timestamps.

Map precision follows the same promotion path. Baidu POI centers are materially
better than former submarket centroids, but two results are sales centers and
two remain ambiguous. Parcel, building, or entrance geometry is required before
computing decision-grade distances to water, transit, schools, or other features.
The 180m glass covers are explicitly visual radii rather than parcel polygons.
Their colors encode the submitted opening year, while the separate evidence
badge continues to encode verification state. Developer-prefixed display names
use brand attribution and do not replace permit-level legal-entity review.

See the [candidate dataset](../sources/beijing-new-home-candidate-dataset.md)
and [pending review](../reviews/pending.md).
