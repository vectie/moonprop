# Local sources

## Inspected paths

- `public/waterdata.json`
- `main/data.mbt`
- `main/trace.mbt`
- `main/main.mbt`
- `main/glue.mbt`
- `public/mapglue.js`
- `public/styles.css`
- local MoonBook executable-book and extension-pack documentation
- local Moondesk pack-app runtime and example pack manifests

## Evidence summary

- The app contains 39 water systems and 16 lakes connected through `inflows` IDs.
- Coordinates use `[latitude, longitude]`, matching Leaflet input order.
- The current browser app loads the same JSON separately in MoonBit and JavaScript.
- The graph is acyclic and all inflow references resolve.
- Twenty-six entities explicitly carry `approx: true`.
- Twelve source/recharge marks have no location and are therefore descriptive only.
- MoonBook's durable layout explicitly owns `raw/`, `wiki/`, `tools/`, `apps/`, and portable app-tool evidence.
- Moondesk's pack layer is a projection/install surface, not the correct canonical data owner.

## Skipped material

- `_build/`, dependency caches, and generated `dist/` code were not treated as evidence.
- No external websites were consulted, because this pass preserves existing data rather than verifying every hydrological claim.
