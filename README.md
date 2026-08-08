# MoonProp Executable Book

MoonProp is a MoonBook-owned geospatial knowledge workspace with a MoonBit and
Rabbita map application. Its domains are Beijing's water network and a
review-gated Beijing new-home candidate snapshot. Property records remain
separate from the water dataset.

## Ownership

- `raw/domains/`: immutable, versioned canonical datasets.
- `schemas/`: machine-readable data contracts.
- `wiki/`: maintained knowledge, provenance, claims, and review state.
- `tools/`: deterministic interfaces that MoonClaw or a human can run.
- `main/` and `public/`: the MoonBit/Rabbita explorer and its Leaflet adapter.
- `dist/`: generated application output.

MoonBook owns durable truth. MoonClaw is enabled as the bounded execution
runtime. MoonDesk should consume the book or a later presentation pack; it does
not own the datasets.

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
```

The canonical water dataset is
`raw/domains/water/beijing-sixth-ring/v1/data.json`. The copy at
`public/waterdata.json` is an application projection and must match it.
The property equivalent is
`raw/domains/real-estate/beijing-new-homes/v1/data.json`, projected to
`public/propertydata.json`.

## Application commands

```sh
tools/water-map/run.sh check
tools/water-map/run.sh test
tools/water-map/run.sh build
tools/water-map/run.sh dev
```

The application has one data owner: MoonBit fetches and validates the public
projection, then passes the accepted JSON to the Leaflet adapter. Search and
selection are shareable browser state:

- `?q=湖` restores a live search.
- `?water=qinghe` opens a water detail.
- both parameters may be combined and work with browser back/forward.
- `?mode=property` opens the property filter.
- `property`, `pq`, `district`, `min_area`, `max_total`, and `evidence` preserve
  a property investigation in the URL.

The property screen is deliberately a candidate explorer rather than a
recommendation engine. It presents dated claims with visible evidence status.
Version 1.4 stores 34 candidates across 11 districts, locates each from a
preserved Baidu Maps POI result, converts the source coordinate to WGS84, and
renders a translucent cover on a satellite basemap. Cover color communicates
the submitted opening year, with a unique pink state for not-yet-opened
projects. Covers are 180m visual radii, not parcel boundaries.
Each project also carries a structured research dossier covering project facts,
land and planning, access, product, timeline, observations, risks, and the next
verification steps. Unknown planning fields remain explicitly marked as pending.
Live unit ingestion, recommendation evaluation, users, and saved searches are
later platform domains.

## Application structure

- `main/app_state.mbt`: load, route, selection, and update/effect state.
- `main/search.mbt`: normalized searchable-domain rules.
- `main/property_data.mbt`: property contracts and range-intersection filters.
- `main/trace.mbt`: deterministic, cycle-safe network traversal.
- `main/main.mbt`: accessible Rabbita views.
- `public/mapglue.js`: Leaflet-only rendering and browser bridges.
- `main/*_wbtest.mbt`: domain, decoding, routing, search, and traversal tests.

## MoonBook commands

From the MoonBook repository:

```sh
moon run cmd/main -- wiki lint /absolute/path/to/moonprop
moon run cmd/main -- wiki state /absolute/path/to/moonprop
moon run cmd/main -- wiki bundle /absolute/path/to/moonprop
moon run cmd/main -- build /absolute/path/to/moonprop
```
