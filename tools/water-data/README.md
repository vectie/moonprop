# Water data tool

This deterministic book-owned tool is the Moonclaw-facing interface to the
canonical Beijing water dataset.

- `validate`: validate graph references, geometry, identifiers, hashes, and projection state.
- `summary`: print dataset identity, review status, and counts.
- `query <id-or-name>`: return matching entities with upstream and downstream IDs.
- `sync-app`: copy canonical data to the browser application's public projection.
- `materialize`: regenerate marked water entity pages without overwriting maintained prose.

Read-only commands require no workspace mutation. `sync-app` and `materialize`
are explicit workspace mutations and should remain reviewable in Moonclaw.

The MoonBook MoonClaw extension routes matching work through the
`moonprop_water_tool_controller` profile in `moonclaw.jobs.json`.
