# MoonProp Product Contract

[English README](../README.md) | [中文文档](../README_CN.md)

## Component Class and Maturity

- **Component class** — MoonBook executable book for industrial history, backed by MoonBit projections, versioned datasets, a local chronicle, geographic explorers and the optional MoonPet companion.
- **Module**: `local/app` (`moon.mod`, preferred target `js`, depends on `moonbit-community/rabbita@0.17.2`).
- **Maturity**: Active domain workspace with review-gated canonical datasets, deterministic validation and projection scripts, whitebox unit tests (`main/*_wbtest.mbt`), and local browser runtime.

## Owned Responsibilities

- **Industrial history** — [The ledger](project/industry-history.json) preserves observed materials and separately authored milestones. Publishing a research journal imports new readings. The chronicle retains prior versions and supports evidence-based corrections, withdrawals and plan follow-up. The [reader](../public/index.html) offers disclosure, recording and occurrence views. Watch state stays in the browser. See the [operating guide](project/industry-history.md).

- **Canonical geospatial datasets**: Versioned immutable datasets under `raw/domains/` for Beijing water systems (`water/beijing-sixth-ring/v1/data.json`), Beijing new-home candidates (`real-estate/beijing-new-homes/v1/data.json`), and Beijing resale community build-year candidates (`real-estate/beijing-resale-communities/v1/data.json`).
- **Machine-readable contracts**: JSON schemas in `schemas/` (`water-system.v1.schema.json`, `real-estate-project.v1.schema.json`, `real-estate-resale-community.v1.schema.json`) and dataset registry metadata in `state/datasets.json`.
- **Maintained wiki knowledge**: Provenance, claims, entity pages, review queues (`wiki/reviews/pending.md`, `wiki/reviews/approved.md`), catalog (`wiki/index.md`), and append-only log (`wiki/log.md`) under `wiki/`.
- **Deterministic tool interfaces**: Validation, summary, query, app projection sync, and entity materialization scripts under `tools/water-data/`, `tools/property-data/`, `tools/resale-data/`, `tools/water-map/`, `tools/moonbook-db/`, and `tools/moonpet/`.
- **Single-owner map explorer**: MoonBit and Rabbita state management, JSON decoding, URL route synchronization, range filtering, and cycle-safe water network traversal in `main/`, paired with Leaflet rendering in `public/mapglue.js`.

## Excluded Responsibilities

- **Recommendation engine and live listings**: The property view is a review-gated candidate explorer with dated claims. Live unit ingestion, recommendation scoring, user accounts, and saved searches belong to later platform domains.
- **Parcel-accurate cadastre**: Property map covers use 180m visual radii derived from preserved Baidu Maps POI results converted to WGS84. They do not represent legal parcel boundaries. Resale points serve as orientation evidence and distinguish address centers from road, landmark, village, or submarket approximations.
- **Presentation host ownership**: MoonDesk may consume the book or presentation packs, and MoonClaw may run bounded tasks, but neither owns canonical dataset truth.
- **Direct edits to projections**: `public/waterdata.json`, `public/propertydata.json`, `public/resaledata.json`, and generated water entity pages are projections that must be synced from canonical files in `raw/domains/`.

## Current Capability Matrix

| Capability | Status | Location / Entry Point | Notes |
| --- | --- | --- | --- |
| Beijing water network dataset and tools | Implemented | `raw/domains/water/beijing-sixth-ring/v1/`, `tools/water-data/run.sh` | Supports `validate`, `summary`, `query`, `sync-app`, and `materialize`. |
| Beijing new-home candidate dataset (v1.4) | Implemented | `raw/domains/real-estate/beijing-new-homes/v1/`, `tools/property-data/run.sh` | 34 candidates across 11 districts with structured research dossiers and pending-field tracking. |
| Beijing resale community dataset (2016+) | Implemented | `raw/domains/real-estate/beijing-resale-communities/v1/`, `tools/resale-data/run.sh` | 115 corrected non-exhaustive candidates across 16 districts, including mixed-cohort double-ring markers. |
| MoonBit / Rabbita map explorer | Implemented | `main/`, `public/mapglue.js`, `tools/water-map/run.sh` | Shareable URL state (`q`, `water`, `mode`, `property`, `pq`, `district`, `min_area`, `max_total`, `evidence`) and deterministic network traversal. |
| PostgreSQL query and cache projection | Implemented | `tools/moonbook-db/run.sh` | Rebuildable local projection with `bootstrap` and `query-properties`. |
| Read-only MoonClaw companion (`pet`) | Implemented | `tools/water-map/run.sh pet`, `tools/moonpet/`, `main/moonpet.mbt` | Serves explorer at `http://127.0.0.1:4178` with PostgreSQL, MoonGate, MoonClaw Cowork, and MoonPet bridge supervision. |
| Live unit ingestion and user accounts | Out of scope | Future platform domains | Explicitly deferred from this executable book. |

## Quick Start and Verification Commands

Run dataset validation and projection sync from the repository root:

```sh
tools/water-data/run.sh validate
tools/property-data/run.sh validate
tools/resale-data/run.sh validate
```

Run MoonBit checks, whitebox tests, and build tasks:

```sh
moon check
moon test
tools/water-map/run.sh check
tools/water-map/run.sh test
tools/water-map/run.sh build
```

Run local interactive modes:

```sh
tools/water-map/run.sh dev
tools/water-map/run.sh pet
```

Validate wiki state from the MoonBook repository:

```sh
moon run cmd/main -- wiki lint /absolute/path/to/moonprop
moon run cmd/main -- wiki state /absolute/path/to/moonprop
```

## Boundaries and Limitations

- **Review-gated evidence**: Factual claims in the water dataset carry descriptive provenance without claim-level citations, so content remains review-gated. Unknown property planning fields stay explicitly marked as pending.
- **Non-exhaustive coverage**: The 34 new-home candidates and 115 resale candidates reflect curated snapshots, not complete market coverage of Beijing.
- **Local companion dependencies**: The `pet` command requires the local dependency chain (PostgreSQL projection, MoonGate, MoonClaw Cowork, and MoonPet bridge) configured as documented in `tools/moonpet/README.md`.
- **Single-target frontend**: `moon.mod` targets `js` for browser execution through Rabbita and Leaflet.
