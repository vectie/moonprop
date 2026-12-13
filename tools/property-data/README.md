# Property data tool

```sh
tools/property-data/run.sh validate
tools/property-data/run.sh summary
tools/property-data/run.sh query 海淀
tools/property-data/run.sh sync-app
tools/property-data/run.sh materialize
tools/property-data/run.sh enrich-locations
```

This tool preserves the evidence boundary: eligibility means that a submitted
range intersects the filter, not that a specific legal unit is available.
Live availability must be checked against the Beijing housing project/building
registry before any recommendation is published.

`enrich-locations` joins the preserved Baidu Maps POI and UID-coordinate
packets, converts BD09MC → BD-09 → GCJ-02 → WGS84, and prints a deterministic preview.
Coordinates come from the selected UID result, never the movable map-view center.
Pass `--write` only when intentionally rebuilding canonical locations. The
180m colored map covers are visual radii, never cadastral parcel boundaries.

The version 1.2 → 1.3 expansion is reproducibly captured by
`tools/property-data/run.sh ingest-expansion`. It expects the version 1.2
baseline and is retained as a historical ingest recipe, not as a recurring
mutation command. Use `--write` only when replaying that exact transition.

The version 1.3 → 1.4 dossier migration is preserved in
`tools/property-data/run.sh add-dossiers`. It creates the shared long-form dossier
contract for all 34 projects while keeping unresearched fields explicit. It is
also a historical one-time migration and expects the exact version 1.3 baseline.
