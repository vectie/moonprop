# Source screen

| Source | Type | Status | Reliability | Reason / next action |
| --- | --- | --- | --- | --- |
| `raw/domains/water/beijing-sixth-ring/v1/data.json` | preserved user-provided structured dataset | included | strong for current application state; mixed for factual authority | Canonical record. Add claim-level citations in a later evidence pass. |
| `main/data.mbt` | application decoder | included | strong implementation evidence | Confirms the field contract used by MoonBit. |
| `main/trace.mbt` | graph and geometry implementation | included | strong implementation evidence | Confirms inflow semantics, nearest-water behavior, and bounds use. |
| `public/mapglue.js` | map renderer | included | strong implementation evidence | Confirms coordinate order and visual projection behavior. |
| `dist/` | generated output | excluded | derived | Build artifact, not a source of durable knowledge. |
| Generic scaffold pages | generated administrative material | excluded | none | Replaced with domain-specific maintained pages. |

## Uncertainty

The source file declares broad provenance categories but does not identify the
specific government pages, news reports, gazetteer records, or OSM revisions
supporting each entity and relationship.
