---
moonbook_type: concept
title: "Water-Network Graph"
summary: "The dataset represents each river, canal, moat, external illustrative segment,"
review_status: pending-review
source_quality: not-source
tags: [concept]
updated_at: 1790744842241
---

# Water-Network Graph

The dataset represents each river, canal, moat, external illustrative segment,
or lake as an entity. Each entity's `inflows` array points upstream to other
entity IDs. Reversing those edges yields direct downstream relationships.

```mermaid
flowchart LR
  Upstream["upstream entity"] -->|listed in inflows| Current["current entity"]
  Current --> Downstream["derived downstream entity"]
```

The current graph is structurally valid: all references resolve and there are
no cycles. This means transitive upstream queries can terminate deterministically.
It does not prove that the modeled hydrology is factually complete.

## Query behavior

`tools/water-data/run.sh query <id-or-name>` returns the entity plus its direct
downstream and transitive upstream IDs. Entity pages materialize direct inflow
and downstream links for browsing.

## Related

- [Water entity catalog](../entities/water/index.md)
- [Dataset source](../sources/beijing-sixth-ring-water-dataset.md)
