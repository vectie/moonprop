# Claims Register

## INDUSTRY-001, Supplier evidence

The [Changping supplier dataset](../sources/changping-industry.md) contains
four manually checked notices for three named suppliers. Twelve research
entries use two primary notices for the same supplier. The records support
the presence of award notices only. Independent payment, recurring demand,
business size and physical facility locations remain under review.

Source coverage: [Beijing Sixth Ring Water Dataset](../sources/beijing-sixth-ring-water-dataset.md)
and [Beijing New-Home Candidate Dataset](../sources/beijing-new-home-candidate-dataset.md).

## WATER-001, Dataset identity

- Claim: Version 1.0.0 contains 39 systems and 16 lakes.
- Support: canonical JSON plus version manifest.
- Confidence: high for the preserved file contents.
- Status: accepted structural claim.

## WATER-002, Geometry volume

- Claim: The dataset contains 2,841 geometry points.
- Support: deterministic traversal of all `paths` and `polys`.
- Confidence: high for the preserved file contents.
- Status: accepted structural claim.

## WATER-003, Network integrity

- Claim: Entity IDs are unique, all inflow references resolve, and the declared
  inflow graph is acyclic.
- Support: `tools/water-data/run.sh validate`.
- Confidence: high for structural integrity, no inference of hydrological truth.
- Status: accepted structural claim.

## WATER-004, Uncertainty inventory

- Claim: 26 entities are flagged approximate and 12 marks have no coordinates.
- Support: canonical JSON plus deterministic validation.
- Confidence: high for recorded flags. Completeness of uncertainty labeling is
  not independently verified.
- Status: accepted with review caveat.

## WATER-005, Hydrological descriptions

- Claim: Individual descriptions, outflows, and source relationships accurately
  describe Beijing's water network.
- Support: broad source classes retained from the original project. No
  claim-level citations.
- Confidence: low to medium pending primary-source review.
- Status: pending review.

## PROPERTY-001, Candidate identity count

- Claim: the submitted 23 rows normalize to 22 unique project names across
  seven districts because 北京润府 was duplicated.
- Support: canonical JSON plus `tools/property-data/run.sh validate`.
- Confidence: high for the preserved snapshot.
- Status: accepted structural claim.

## PROPERTY-002, Default filter intersection

- Claim: all 34 project ranges intersect the default area-at-least-100㎡ and
  total-price-at-most-1000万元 filters.
- Support: deterministic range-intersection logic and tests.
- Confidence: high for the stored ranges, no inference that one current unit
  satisfies both conditions.
- Status: accepted structural claim with required wording caveat.

## PROPERTY-003, Current availability and price

- Claim: each project remains on sale at the submitted price range.
- Support: user snapshot plus partial external screening, no complete live
  permit/building/unit evidence chain.
- Confidence: low and rapidly expiring.
- Status: pending review, prohibited as an unqualified recommendation claim.

## PROPERTY-004, Layout quality

- Claim: qualifying units are square and north-south ventilated.
- Support: attributed prose and a small number of portal floorplan labels.
- Confidence: low until exact floorplans and building stacks are reviewed.
- Status: pending review.

## PROPERTY-005, Baidu POI location coverage

- Claim: all 34 projects have a preserved Baidu result and converted WGS84
  point. 27 match exact/normalized names, 2 are sales centers, and 5 are
  ambiguous.
- Support: `baidu-poi-verification.json`, deterministic conversion tool, and
  `tools/property-data/run.sh validate`.
- Confidence: high for the stored search results and deterministic conversion,
  mixed for whether each POI represents the project parcel.
- Status: accepted structural claim with parcel-boundary caveat.

## PROPERTY-006, Expansion packet normalization

- Claim: the second submitted packet adds 12 unique candidates and revises five
  existing records, producing 34 projects across 11 districts.
- Support: preserved expansion packet, deterministic ingest tool, canonical
  JSON, and `tools/property-data/run.sh validate`.
- Confidence: high for stored normalization, low for unverified market claims.
- Status: accepted structural claim with review-gated factual contents.

## PROPERTY-007, Unopened-state classification

- Claim: 朗月和风 should be displayed as unopened because the packet supplies a
  land-acquisition date and contradictory “待售/在售” wording instead of a
  verified opening.
- Support: preserved expansion packet and explicit canonical conflict note.
- Confidence: medium for the conservative classification. Current permit and
  sale state still need official verification.
- Status: pending official opening/permit review.

## PROPERTY-008, Dossier coverage

- Claim: all 34 canonical projects carry a versioned structured dossier with
  project facts, land/planning, access, product, timeline, observations, risks,
  and next-check sections.
- Support: JSON Schema, deterministic validation, canonical JSON, and generated
  property pages.
- Confidence: high for structural coverage. Factual completeness remains low
  where individual fields are explicitly marked `待补` or `待核`.
- Status: accepted structural claim with research-completeness gate.

## PROPERTY-009, Resale build-year candidate collection

- Claim: version 1.2.0 contains 115 Beijing resale community or named-phase
  candidates across all 16 districts, including 64 candidates from a
  district- and submarket-scoped citywide expansion, with at least one portal-reported building
  completion year of 2016 or later.
- Support: canonical JSON, checksum-bound manifest, JSON Schema validation,
  Anjuke community pages, 5i5j listing indexes, and one 楼盘网 community page
  inspected on 2026-08-09.
- Confidence: high for the preserved dataset structure and threshold
  derivation, provisional for the commercial portals' reported years.
- Status: accepted structural claim with building-level verification gate.

## PROPERTY-010, Mixed-year resale scope

- Claim: 25 resale candidates contain both pre-2016 and qualifying reported
  years. Only the 2016-or-later cohorts are admitted by the dataset.
- Support: deterministic comparison of every reported year against the
  inclusive 2016 threshold.
- Confidence: high for the derivation, low for exact building-number scope
  because the inspected pages do not map year cohorts to buildings.
- Status: accepted derivation with unresolved building map.
