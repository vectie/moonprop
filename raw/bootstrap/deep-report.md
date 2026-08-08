# From Map Prototype to Executable Geospatial Book

## Executive summary

MoonProp now separates durable knowledge from presentation. The Beijing water
dataset belongs to MoonBook, the MoonBit/Rabbita map is executable book-owned
behavior, Moonclaw is the bounded worker, and a future Moondesk pack can expose
the verified application without taking ownership of water or property data.

## Data architecture

| Layer | Current path | Responsibility |
| --- | --- | --- |
| Canonical data | `raw/domains/water/beijing-sixth-ring/v1/data.json` | Immutable dataset version |
| Contract | `schemas/water-system.v1.schema.json` | Structural shape |
| Provenance | versioned `manifest.json` and `provenance.json` | Identity, checksum, limits, review posture |
| Maintained knowledge | `wiki/` | Sources, concepts, claims, evidence, reviews |
| Deterministic behavior | `tools/water-data/` | Validate, query, sync, materialize |
| Application | `main/`, `public/`, `dist/` | Interactive map projection |

```mermaid
flowchart LR
  Raw["MoonBook canonical dataset"] --> Tool["water-data tool"]
  Tool --> Wiki["maintained wiki and entities"]
  Tool --> Public["browser data projection"]
  Public --> App["MoonBit/Rabbita map"]
  Claw["Moonclaw"] --> Tool
  App --> Desk["future Moondesk presentation pack"]
```

## Technical proof

The preserved JSON contains 39 systems, 16 lakes, and 2,841 geometry points.
Every entity ID is unique, every inflow reference resolves, and the directed
inflow graph is acyclic. The manifest binds the canonical file to SHA-256
`347e52d3d1e33aad2b12e685e817477e20cb3f094be0bcacc3abbfef227efccb`.

## Limits

Structural integrity is not the same as factual authority. Twenty-six entities
are explicitly approximate, twelve marks lack coordinates, and the original
file supplies source classes rather than claim-level citations. These gaps are
retained in provenance and the pending-review queue rather than smoothed into a
false verified status.

## Real-estate extension

Real-estate data should reuse the architecture, not the schema. Listings need
their own identifiers, lifecycle, prices, property attributes, source and
freshness records, geospatial indexes, and privacy rules. The dataset registry
can host both domains while their schemas and evidence policies remain separate.

## Evidence and limits

This report is grounded in the preserved dataset, current application code,
deterministic local validation, and local MoonBook/Moonclaw/Moondesk ownership
contracts. It does not independently verify the hydrological descriptions
against external primary sources.
