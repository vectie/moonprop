# Overview

MoonProp has been converted from a map-only prototype into an executable
geospatial knowledge book. The original water JSON is preserved as versioned,
checksum-bound canonical data. Its browser copy is explicitly a projection.
The maintained source record is the
[Beijing Sixth Ring Water Dataset](../sources/beijing-sixth-ring-water-dataset.md).
The first separate property domain is the
[Beijing New-Home Candidate Dataset](../sources/beijing-new-home-candidate-dataset.md),
which preserves 34 deduplicated projects across 11 districts as attributed,
review-gated claims from two submitted packets.

A second real-estate dataset now keeps resale discovery separate from new-home
projects. The [Beijing Resale Community Build-Year Candidates](../sources/beijing-resale-community-candidates.md)
contains 115 community or named-phase candidates across all 16 Beijing districts
after district-scoped Haidian and citywide coverage passes.
Its only eligibility rule is physical building completion in 2016 or later.
Twenty-five mixed-year communities retain their older excluded cohorts explicitly.
None of the portal-reported years is promoted to official building proof.

The [Changping industry layer](../sources/changping-industry.md) groups
national procurement results by the published supplier address. A separate
review section links each one-person service hypothesis to its primary notice.
The current snapshot has semiconductor examples only. No service payments
or production locations have been verified.

The book provides a schema, provenance record, dataset registry, deterministic
validation/query/materialization tool, 55 generated entity pages, and an app
tool wrapper for the MoonBit/Rabbita explorer. The explorer now has live search,
shareable URL state, deterministic graph traversal, explicit loading and error
states, keyboard focus management, and responsive map/list layouts.

## Architecture

```mermaid
flowchart LR
  Raw["MoonBook canonical data"] --> DataTool["domain data tools"]
  DataTool --> Wiki["maintained wiki"]
  DataTool --> Projection["public data projection"]
  Projection --> App["MoonBit water + property explorer state"]
  App --> Leaflet["Leaflet rendering adapter"]
  MoonClaw["MoonClaw runtime"] --> DataTool
  Leaflet --> MoonDesk["future MoonDesk pack"]
```

MoonBit is the sole browser data owner. It fetches and validates the public
projection before passing accepted JSON to Leaflet. This prevents split loading
and error states. Query and selection live in `q` and `water` URL parameters,
so a result is linkable and browser history remains meaningful.

Property mode adds shareable project, district, area, total-price, evidence,
and query state. Its filters deliberately implement candidate-range
intersection. They do not claim live unit availability. Project centers now
come from preserved Baidu POI results converted to WGS84. Satellite mode uses
translucent opening-year-colored 180m covers for orientation, including a
distinct unopened state. Separate badges retain evidence quality. Those covers
are not cadastral parcel geometry.

Every property now also has a structured long-form dossier modeled on the
submitted reference: project facts, land and planning, access, product and
floorplans, timeline, observations, risks, and next checks. Evidence labels sit
beside individual facts. Unknown fields remain visibly `待补` or `待核`, allowing
future source packets to deepen the record without converting guesses into facts.

The correct primary form is MoonBook plus MoonClaw tools. A MoonDesk pack is
useful later for discoverability and presentation, after the app/tool interface
is stable. This release establishes that interface but does not yet create a
pack or claim to be a production real-estate platform.

## Evidence posture

Structural checks pass, but factual source review remains open. The current
water data is suitable for continued product development with visible
uncertainty. It should not yet drive high-stakes real-estate claims without
source-level verification.
