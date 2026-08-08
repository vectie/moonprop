# Evidence

## WATER-E001 — Preserved source

- Record: `raw/domains/water/beijing-sixth-ring/v1/data.json`
- Bound SHA-256: `347e52d3d1e33aad2b12e685e817477e20cb3f094be0bcacc3abbfef227efccb`
- Supports: WATER-001, WATER-002, WATER-004.

## WATER-E002 — Manifest and provenance

- Records: version `manifest.json` and `provenance.json` beside the canonical
  dataset.
- Supports: dataset identity, coordinate convention, preservation history, and
  known limitations.

## WATER-E003 — Deterministic validator

- Command: `tools/water-data/run.sh validate`
- Checks: identifiers, references, geometry coordinates, label coordinates,
  marks, graph cycles, manifest checksum, and projection synchronization.
- Supports: WATER-003 and the counted portions of WATER-001/002/004.

## Evidence gap

No claim-level primary-source package has been ingested yet. WATER-005 remains
open and individual entity pages retain a pending-review posture.
