# Execution Evidence

Validation commands, outcomes, and handoff evidence for PlanBook-driven work.

## Evidence

### 2026-08-08 — MoonProp executable-book bootstrap

| Surface | Command | Outcome |
| --- | --- | --- |
| JSON contract | Python `jsonschema.validate` | Passed |
| Domain validation | `tools/water-data/run.sh validate` | Passed: 55 entities, 2,841 points, resolved references, acyclic graph |
| Projection binding | SHA-256 across raw/public/dist | All equal to manifest digest |
| Wiki health | MoonBook `wiki lint` | No findings |
| MoonBit compile | `moon check --target js --warn-list +73` | Passed with no warnings |
| MoonBit tests | `moon test --target js -v` | Passed: 8 tests covering search, graph traversal, spatial selection, decoding, and route helpers |
| Map artifact | `tools/water-map/run.sh build` | `dist/` generated successfully |
| Formatting/contracts | `moon info && moon fmt` | Passed |
| Mobile interaction | In-app browser at 390×844 | Live search, selection, focus transfer, URL state, and browser back passed |
| Desktop layout | In-app browser at 1440×900 | Search-first rail and map rendered without overlap or clipping |
| Browser diagnostics | In-app browser console | No errors or warnings during search, selection, direct-link, and back navigation checks |

### 2026-08-08 — Explorer stabilization upgrade

- Removed the second browser-side JSON fetch; MoonBit now owns load and decode.
- Replaced change-only filtering with live input search and a recoverable empty state.
- Added shareable `q` and `water` route state with popstate restoration.
- Added explicit loading, failure/retry, focus, and map-status feedback.
- Escaped dataset text before Leaflet HTML rendering and constrained runtime values.
- Reworked portrait, landscape, and desktop composition around minimum touch targets.
- Added eight executable regression tests.

Residual evidence gap: factual water claims still need claim-level authoritative
sources. This does not block structural storage or tool execution, but it does
block treating the map as precise recommendation evidence.

### 2026-08-08 — Beijing new-home candidate ingestion

| Surface | Command | Outcome |
| --- | --- | --- |
| Domain validation | `tools/property-data/run.sh validate` | Passed: 22 unique projects across 7 districts |
| Deduplication | Deterministic identity normalization | Preserved 23 submitted rows as 22 entities; 北京润府 retains both submitted sections |
| Evidence classification | Source review plus canonical validation | 9 partially verified, 3 unverified, 10 conflicted |
| Projection binding | SHA-256 across raw/public/dist | Must equal the property manifest digest |
| Entity materialization | `tools/property-data/run.sh materialize` | Generated 22 review-gated entity pages and an index |
| Application behavior | `moon test --target js -v` | Passed: 16 tests; covers range-intersection filters, evidence and location labels, search, rendering values, marker IDs, and JSON fail-closed decoding |
| Browser behavior | In-app browser on production build | Passed at 1440×900, 390×844, and 844×390 with no horizontal overflow |
| Filter and route behavior | Browser interaction checks | District, evidence, numeric filters, card/map selection, deep links, back navigation, and empty state passed |
| Browser diagnostics | Browser console | No errors or warnings across both explorer modes |

The default 100㎡ / 1000万元 filters operate on submitted project ranges. A
match means the ranges intersect the request, not that a particular saleable
unit has been proved to satisfy both conditions. Official project, permit,
building, and unit identifiers remain a critical review gate.

### 2026-08-08 — Baidu POI and glass-map upgrade

| Surface | Outcome |
| --- | --- |
| Baidu POI verification | 22/22 records preserve selected result, address, UID, URL, and UID-result BD09MC coordinate; map-view centers are rejected |
| Name matching | 18 exact/normalized names, 2 sales centers, 2 ambiguous results |
| Coordinate conversion | Deterministic `BD09MC → BD-09 → GCJ-02 → WGS84` tool with bounded Beijing validation |
| Spatial presentation | Shared Baidu normal-map baselayer plus evidence-colored 180m translucent covers |
| Boundary semantics | Every cover is marked `visual-radius-not-parcel-boundary`; parcel-distance use remains review-gated |
| Desktop visual QA | Selected deep link opens at zoom 15 with one focused glass cover, readable source detail, and no horizontal overflow |
| Mobile visual QA | 390×844 property overview keeps 44px mode targets, Baidu normal-map context, clean label hierarchy, and no horizontal overflow |
| Mode isolation | Water, new-home, and resale modes keep one coordinate-correct Baidu normal basemap while isolating their own overlays |
| Browser diagnostics | Baidu normal-map tiles completed without failed images; console contained no warnings or errors |

### 2026-08-08 — Candidate expansion and launch-state upgrade

| Surface | Outcome |
| --- | --- |
| Source preservation | Preserved the second user packet verbatim under `raw/bootstrap/` and replayed it through a deterministic ingest script |
| Canonical dataset | Advanced to version 1.3.0 with 34 projects across 11 districts; 12 candidates added and 5 existing records revised |
| Evidence classification | 13 partially verified, 7 unverified, and 14 conflicted |
| Baidu POI audit | 27 exact/normalized project names, 2 sales centers, and 5 ambiguous/related results |
| Normalization | Stored 京熙润府 under 房山 while retaining its conflicting 通州 source section; kept its developer visibly unresolved |
| Launch-state semantics | Stored 朗月和风 as `尚未开盘` pending official launch evidence; map renders it with the unique unopened color |
| Developer display | Prepends developer brand only where the project name does not already contain it |

| Schema and tool validation | Passed Node syntax checks, property tool validation, and JSON Schema validation: 34 projects, 11 districts, 34 default range intersections |
| MoonBit and build | `moon fmt`, `moon info`, warning-clean JS check, 16/16 tests, and release build passed |
| Projection binding | Canonical, public, and dist property JSON all equal SHA-256 `aa66c3ac0b55ae7e48ce01be05d5fbadb273dd0a8a83e9ce67fec04f2054ac0c` |
| MoonBook | Wiki lint reported no findings; state, knowledge bundle, and book build completed |
| Browser QA | Production build showed 34 projects / 11 districts / v1.3; selected 朗月和风 rendered one pink cover labeled `尚未开盘`, developer `绿城中国`, and no console warnings or errors |

### 2026-08-08 — Structured property dossier upgrade

| Surface | Outcome |
| --- | --- |
| Reference preservation | Stored the supplied long-form property example under `raw/bootstrap/` as a format reference, not verified candidate evidence |
| Canonical coverage | Version 1.4.0 adds dossier format 1.0 to all 34 projects |
| Information architecture | Project facts, land/planning, access, product/floorplans, timeline, observations, risks, and next checks |
| Uncertainty handling | Every fact carries an evidence state; missing values render as `待补` or `待核` |
| Entity projection | Regenerated all 34 property wiki pages with the complete dossier structure |
| Application validation | JSON Schema, deterministic validation, warning-clean MoonBit compilation, and 17/17 tests passed |
| Projection binding | Canonical, public, and dist property JSON equal SHA-256 `ffcac48684219633e2fe3a61dd938bd4bcef3006b92eb47476c9e6676921be2c` |
| Browser QA | 嘉棠璟樾 deep link rendered all dossier sections and fact-level evidence labels at desktop and 390×844; console contained no warnings or errors |
