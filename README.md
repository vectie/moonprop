<img align="right" src="assets/moonprop.svg" width="88" height="88" alt="MoonProp" />

# MoonProp Executable Book

[中文文档](README_CN.md) | [Product Contract](docs/PRODUCT_CONTRACT.md)

MoonProp records industrial change, starting with China's semiconductor supply chain.
Open the [chronicle](dist/index.html) to follow a project across disclosures, match
plans to reported progress and inspect the cited pages. A MoonBit projection saves
first readings from MoonTown's published research independently of reviewed events.
See the [replay and append guide](docs/project/industry-history.md).

The [fab atlas](dist/semiconductors/index.html#fabs) and [industry network](dist/semiconductors/index.html#paths)
provide geographic and supply-chain context. The [Beijing explorer](dist/map.html)
retains water, housing and Changping industry datasets and requires HTTP.

## Ownership

- `raw/domains/`: immutable, versioned canonical datasets.
- `schemas/`: machine-readable data contracts.
- `wiki/`: maintained knowledge, provenance, claims, and review state.
- `tools/`: deterministic interfaces that MoonClaw or a human can run.
- `tools/moonbook-db/`: rebuildable PostgreSQL query and cache projection.
- `main/` and `public/`: the MoonBit/Rabbita explorer and its Leaflet adapter.
- `dist/`: generated application output.

MoonBook owns durable truth. MoonClaw is enabled as the bounded execution
runtime. MoonDesk should consume the book or a later presentation pack. It does
not own the datasets.

## Build requirements

Install MoonBit and Node.js 22.13 or later. Run `moon update` and `moon install`
for the MoonBit packages. The map, site, data commands, and keeper come from
MoonBit source. The browser bundles in `dist/` and `site/` can be regenerated
with `tools/water-map/run.sh build` and checked with `tools/water-map/run.sh verify`.
The map uses the local Leaflet distribution. Only the development server
command uses Warren.

For database queries and MoonPet, install the PostgreSQL driver with
`npm ci --prefix tools/moonbook-db`. Run `tools/moonpet/run.sh check` for
offline tests. The optional `tools/moonpet/run.sh live-eval` requires a running
local companion and makes model requests.

## Data commands

```sh
tools/water-data/run.sh validate
tools/water-data/run.sh summary
tools/water-data/run.sh query 北运河
tools/water-data/run.sh sync-app
tools/water-data/run.sh materialize

tools/property-data/run.sh validate
tools/property-data/run.sh summary
tools/property-data/run.sh query 海淀
tools/property-data/run.sh sync-app
tools/property-data/run.sh materialize

tools/resale-data/run.sh validate
tools/resale-data/run.sh enrich
tools/resale-data/run.sh sync-app

tools/moonbook-db/run.sh bootstrap
tools/moonbook-db/run.sh query-properties 北京城建
```

The canonical water dataset is
`raw/domains/water/beijing-sixth-ring/v1/data.json`. The copy at
`public/waterdata.json` is an application projection and must match it.
The property equivalent is
`raw/domains/real-estate/beijing-new-homes/v1/data.json`, projected to
`public/propertydata.json`.
Resale community build-year candidates live at
`raw/domains/real-estate/beijing-resale-communities/v1/data.json` and project to
`public/resaledata.json`.

## Application commands

```sh
tools/water-map/run.sh check
tools/water-map/run.sh test
tools/water-map/run.sh build
tools/water-map/run.sh verify
tools/water-map/run.sh dev
tools/water-map/run.sh pet
```

`pet` builds and serves the explorer at `http://127.0.0.1:4178` with 小爪, a
read-only MoonClaw companion that routes questions through the MoonBook keeper
query policy. The command starts and supervises the full local dependency
chain: PostgreSQL projection, MoonGate model routing, MoonClaw Cowork, and the
MoonPet bridge. Structured map questions use the customized
`skills/moonbook-keeper-query/SKILL.md`, versioned result caching, and a bounded
keeper worker pool. Broader questions keep the normal wiki-query route. See
`tools/moonpet/README.md` for checkout overrides, loopback ports, and optional
token settings.

The Beijing explorer fetches and validates its public projections in MoonBit
before passing them to Leaflet. Existing query links redirect to `map.html`.

- `?q=湖` restores a live search.
- `?water=qinghe` opens a water detail.
- both parameters may be combined and work with browser back/forward.
- `?mode=property` opens the property filter.
- `?mode=resale` opens the 2016+ resale-community map.
- `property`, `pq`, `district`, `min_area`, `max_total`, and `evidence` preserve
  a property investigation in the URL.

The property screen is a candidate explorer, not a recommendation engine. It
presents dated claims with visible evidence status.
Version 1.4 stores 34 candidates across 11 districts, locates each from a
preserved Baidu Maps POI result, converts the source coordinate to WGS84, and
renders a translucent cover on the shared Baidu normal-map baselayer. Cover color communicates
the submitted opening year, with a unique pink state for not-yet-opened
projects. Covers are 180m visual radii, not parcel boundaries.
Each project also carries a structured research dossier covering project facts,
land and planning, access, product, timeline, observations, risks, and the next
verification steps. Unknown planning fields remain explicitly marked as pending.
Live unit ingestion, recommendation evaluation, users, and saved searches are
later platform domains.

The resale screen draws 115 corrected, still non-exhaustive community or named-phase candidates across all 16 Beijing districts, including 15 from the Haidian district audit. Marker
color follows the earliest qualifying completion year, and a double ring means
the same community also contains older reported cohorts. Map points are orientation
evidence only, and the UI distinguishes community/address centers from road,
related-place, landmark, village, and submarket approximations.

## Application structure

- `main/app_state.mbt`: load, route, selection, and update/effect state.
- `main/search.mbt`: normalized searchable-domain rules.
- `main/property_data.mbt`: property contracts and range-intersection filters.
- `main/resale_data.mbt`: resale completion-year and mixed-cohort contracts.
- `main/trace.mbt`: deterministic, cycle-safe network traversal.
- `main/main.mbt`: accessible Rabbita views.
- `main/leaflet.mbt`, `geodesy/projection.mbt` and the layer modules render the map via the bundled Leaflet library.
- `main/*_wbtest.mbt`: domain, decoding, routing, search, and traversal tests.

## MoonBook commands

From the MoonBook repository:

```sh
moon run cmd/main -- wiki lint /absolute/path/to/moonprop
moon run cmd/main -- wiki state /absolute/path/to/moonprop
moon run cmd/main -- wiki bundle /absolute/path/to/moonprop
moon run cmd/main -- build /absolute/path/to/moonprop
```
