# Synthesis brief

## Executive answer

MoonProp should be an executable MoonBook, not primarily a Moondesk pack. The
water data is now a versioned raw-domain dataset with a schema, checksum,
provenance record, maintained source page, generated entity projection, and
deterministic tool boundary. Moonclaw is enabled to execute bounded validation,
query, synchronization, and materialization work.

## Verified

- The preserved file contains 55 unique entities and 2,841 geometry points.
- Its inflow graph has no missing references or cycles.
- The canonical checksum matches the manifest and browser projection.
- The current app remains buildable from `main/` and `public/`.

## Provisional

- Descriptions, source attributions, and some flow relationships remain
  unverified beyond the user-provided dataset.
- Approximate geometry and descriptive marks need claim-level review before
  being presented as authoritative hydrology.

## Durable ontology

- Source: Beijing Sixth Ring water dataset.
- Entities: one generated page per system or lake.
- Concepts: domain data ownership, water-network graph, geospatial conventions,
  and cross-domain separation.
- Synthesis: current dataset coverage, claims, evidence, and maintenance gaps.

## Future real-estate direction

Add real estate under a distinct versioned root such as
`raw/domains/real-estate/<region>/<version>/`. Reuse registry, schema,
provenance, validation, query, and app-projection patterns. Do not extend the
water schema with listing fields.
