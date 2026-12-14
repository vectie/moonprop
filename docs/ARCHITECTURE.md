# MoonProp Architecture

MoonProp is a MoonBook executable book and geospatial explorer built in MoonBit (`local/app` in `moon.mod`, preferred target `js`, importing `moonbitlang/async@0.22.10` and `moonbit-community/rabbita@0.17.2`). MoonBook owns durable truth in versioned datasets and maintained wiki pages. MoonClaw runs bounded tasks against deterministic tools. MoonDesk consumes built presentation surfaces without taking ownership of canonical data.

For scope limits and capability status, see [Product Contract](PRODUCT_CONTRACT.md). For workspace governance and skill routing, see [AGENTS.md](../AGENTS.md), [KEEPER.md](../KEEPER.md), and [RESOLVER.md](../RESOLVER.md).

## Layer Overview

```text
raw/domains/ + schemas/          Canonical immutable JSON datasets and contracts
        |
        v  (tools/*-data/run.sh validate, sync-app, materialize)
public/*data.json + wiki/        App projections and maintained knowledge pages
        |                                       |
        v                                       v  (tools/moonbook-db/run.sh bootstrap)
main/ + geodesy/ (Rabbita/JS)    PostgreSQL projection + tools/keeper/
        |                                       ^
        v                                       |
Browser Leaflet map + 小爪 UI ---> MoonPet bridge -> MoonClaw -> MoonGate
```

## Module and Package Structure

Six MoonBit packages live inside the `local/app` module:

- `geodesy/` holds coordinate conversion and projection math in `projection.mbt`, including Baidu Maps POI conversion to WGS84.
- `main/` implements the Rabbita explorer, URL routing, dataset decoding, filtering, network traversal, and Leaflet bindings:
  - `app_state.mbt` and `main.mbt` manage application state, effects, route sync, and accessible views.
  - `data.mbt`, `property_data.mbt`, and `resale_data.mbt` decode water, new-home, and resale projections and enforce range-intersection and mixed-cohort rules.
  - `search.mbt` and `trace.mbt` run normalized domain search and cycle-safe water network traversal.
  - `leaflet.mbt`, `water_layers.mbt`, `property_layers.mbt`, `glue.mbt`, and `browser.mbt` bind to the local Leaflet assets under `public/vendor/`.
  - `moonpet.mbt` connects the in-app 小爪 panel to the local MoonPet bridge.
  - `*_wbtest.mbt` files cover decoding, projection, routing, search, traversal, and companion behavior.
- `presentation/` contains the presentation entry point (`main.mbt`).
- `tools/datasets/` compiles the MoonBit dataset CLI (`main.mbt`, `validate.mbt`, `dossier.mbt`, `pages.mbt`, `upgrade.mbt`) used by shell wrappers.
- `tools/keeper/` implements the MoonBit keeper HTTP server, catalog queries, parameterized SQL helpers, database driver bridge, MoonGate client, and evaluation (`server.mbt`, `catalog.mbt`, `database.mbt`, `sql.mbt`, `gateway.mbt`, `keeper.mbt`, `evaluation.mbt`).
- `tools/runtime/` shares common runtime helpers (`runtime.mbt`) across tool packages.

Outside MoonBit packages, deterministic shell wrappers under `tools/water-data/`, `tools/property-data/`, `tools/resale-data/`, `tools/water-map/`, `tools/moonbook-db/`, and `tools/moonpet/` expose stable entry points for both humans and MoonClaw.

## Data and Control Flow

1. **Canonical ingestion and projection**: Versioned datasets live in `raw/domains/water/beijing-sixth-ring/v1/data.json`, `raw/domains/real-estate/beijing-new-homes/v1/data.json`, and `raw/domains/real-estate/beijing-resale-communities/v1/data.json`, governed by JSON Schemas in `schemas/` and tracked in `state/datasets.json`. Running `sync-app` validates a dataset and updates its matching projection in `public/waterdata.json`, `public/propertydata.json`, or `public/resaledata.json`.
2. **Single-owner browser state**: The compiled MoonBit frontend fetches and validates the JSON projections in `public/`, converts coordinates via `geodesy/projection.mbt`, and passes accepted records to the Leaflet layer modules. Shareable query parameters (`q`, `water`, `mode`, `property`, `pq`, `district`, `min_area`, `max_total`, `evidence`) stay synchronized with browser history.
3. **Read-only companion queries**: Launching `tools/water-map/run.sh pet` serves the built bundle at `http://127.0.0.1:4178` alongside the loopback MoonPet bridge. MoonClaw interprets each question and selects either a typed `moonprop_catalog_query` call or the bounded maintained-knowledge path. MoonPet validates the call, executes parameterized PostgreSQL helpers backed by `tools/moonbook-db/`, and returns a versioned `moonbook.pet-evidence.v1` packet under `skills/moonbook-keeper-query/SKILL.md`. See [MoonPet Query Bridge](../tools/moonpet/README.md) for cache keys and pool behavior.

## Ownership Boundaries

- **Canonical truth stays in `raw/domains/` and `wiki/`**: Generated projections (`public/*data.json`, `dist/`, `site/`, and generated water entity pages) are disposable build or sync artifacts.
- **Separate domain roots**: Water systems, new-home candidates, and resale communities keep independent schemas, datasets, and UI modes.
- **Review-gated claims**: Water provenance lacks claim-level citations and stays review-gated. Unknown property planning fields stay explicitly marked pending.
- **Rebuildable local services**: PostgreSQL (`.tmp/moonbook-db/`), MoonGate, and MoonClaw Cowork remain local execution dependencies and never become canonical data stores.
