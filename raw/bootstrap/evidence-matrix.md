# Evidence matrix

| Claim or theme | Source | Evidence | Support | Uncertainty | Target page |
| --- | --- | --- | --- | --- | --- |
| The preserved dataset contains 55 unique water entities. | canonical `data.json`; validation tool | 39 systems plus 16 lakes; unique IDs validated. | strong | None for structural count. | `wiki/sources/beijing-sixth-ring-water-dataset.md` |
| Inflow references form an acyclic graph. | `data.json`; `tools/water-data` | All references resolve and DFS cycle validation passes. | strong | Hydrological correctness of each declared edge remains source-level review work. | `wiki/concepts/water-network-graph.md` |
| Coordinates are WGS84 latitude then longitude. | data shape; Leaflet calls in `public/mapglue.js` | Arrays are passed directly to Leaflet as `[lat,lng]`. | strong | Original extraction tooling and OSM revision are absent. | `wiki/concepts/geospatial-data-conventions.md` |
| The dataset has significant explicit uncertainty. | `data.json` | 26 entities use `approx: true`; 12 marks lack coordinates. | strong | The meaning and threshold of `approx` is not formally defined. | `wiki/synthesis/claims.md` |
| Claim-level provenance is incomplete. | `provenance.json`; existing UI footer | Only broad source classes are declared. | strong | Specific citations must be recovered or researched. | `wiki/reviews/pending.md` |
| MoonBook should own the dataset and tool, with Moondesk downstream. | local MoonBook/Moondesk contracts | MoonBook owns durable truth and tools; Moondesk projects apps. | strong architectural evidence | A future pack still needs an app-area and presentation contract. | `wiki/concepts/domain-data-ownership.md` |
