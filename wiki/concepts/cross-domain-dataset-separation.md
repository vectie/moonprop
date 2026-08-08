---
moonbook_type: concept
title: "Cross-Domain Dataset Separation"
summary: "Water and real estate share a book and dataset registry, not a single schema."
review_status: pending-review
source_quality: not-source
tags: [concept]
updated_at: 1786193812506
---

# Cross-Domain Dataset Separation

Water and real estate share a book and dataset registry, not a single schema.

Water records describe relatively stable named features, geometry, and network
relationships. Property records need listing IDs, lifecycle and freshness,
prices, address normalization, attributes, source rights, privacy controls, and
potentially frequent revisions.

Real-estate versions live under `raw/domains/real-estate/` with their own
schema, manifest, provenance, and review policy. Version 1.4.0 contains a
review-gated candidate dataset rather than live listings. Cross-domain outputs
such as distance-to-river or recommendation scores should be derived records
that cite both source dataset versions and the algorithm version.

This separation prevents listing churn from rewriting the water source and
prevents illustrative water geometry from masquerading as precise cadastral
evidence.

See the [property candidate source](../sources/beijing-new-home-candidate-dataset.md)
and [real-estate claim lifecycle](./real-estate-claim-lifecycle.md).
