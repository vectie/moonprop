# MoonProp Knowledge Book

MoonProp is an executable MoonBook for Beijing water-network knowledge and
review-gated real-estate candidates that may later be analyzed against it.

## Current domain

- [Beijing Sixth Ring water dataset](./sources/beijing-sixth-ring-water-dataset.md)
- [Water entity catalog](./entities/water/index.md)
- [Water-network graph](./concepts/water-network-graph.md)
- [Geospatial conventions](./concepts/geospatial-data-conventions.md)
- [Beijing new-home candidate dataset](./sources/beijing-new-home-candidate-dataset.md)
- [Property candidate catalog](./entities/property/index.md)
- [Real-estate claim lifecycle](./concepts/real-estate-claim-lifecycle.md)

The current version preserves 39 water systems and 16 lakes. It contains 2,841
geometry points, 26 entities explicitly marked approximate, and 12 source or
recharge marks without coordinates.

The real-estate version contains 34 unique project candidates from two user
snapshots dated 2026-08-08. Market values are attributed claims with visible
verification states; fourteen records have identified conflicts.

## Ownership model

- **MoonBook** owns canonical datasets, provenance, maintained knowledge, and
  deterministic tools.
- **MoonClaw** may run those tools as a bounded execution layer.
- **MoonDesk** may later present the verified app as a pack, but does not own
  the domain records.

See [Domain data ownership](./concepts/domain-data-ownership.md) and
[Cross-domain dataset separation](./concepts/cross-domain-dataset-separation.md).

## Operator entry points

```sh
tools/water-data/run.sh validate
tools/water-data/run.sh summary
tools/water-data/run.sh query qinghe
tools/water-data/run.sh sync-app
tools/water-data/run.sh materialize

tools/property-data/run.sh validate
tools/property-data/run.sh summary
tools/property-data/run.sh query 海淀
tools/property-data/run.sh sync-app
tools/property-data/run.sh materialize

tools/water-map/run.sh check
tools/water-map/run.sh dev
```

## Review posture

Both datasets are structurally validated and checksum-bound. The hydrological
descriptions and geometries retain the original project's broad source classes,
but do not yet have claim-level URLs, dates, or quotations. Treat it as
source-preserved and pending factual review, not as engineering survey data.
Property prices, availability, opening dates, and layouts remain review-gated
and are not live recommendations.

- [Overview](./synthesis/overview.md)
- [Claims register](./synthesis/claims.md)
- [Pending review](./reviews/pending.md)
- [Activity log](./log.md)
