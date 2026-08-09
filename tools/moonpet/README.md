# MoonPet query bridge

MoonPet serves the built MoonProp explorer and exposes one same-origin,
loopback-only chat route. MoonClaw first interprets the complete natural-language
question and chooses either a typed `moonprop_catalog_query` call or the bounded
maintained-knowledge route. MoonPet strictly validates the proposed call and
executes only parameterized PostgreSQL helpers, then supplies the result to
MoonClaw as versioned evidence under `skills/moonbook-keeper-query/SKILL.md`.
No keyword classifier controls the primary route.

The prompt requires MoonClaw to follow the book-owned pet policy, answer from a
sanitized `moonbook.pet-evidence.v1` packet or bounded maintained knowledge,
preserve review gates, suppress internal evidence locations, and leave durable
promotion to the MoonBook keeper.

```sh
tools/moonpet/run.sh check
tools/moonpet/run.sh build
```

The second command builds the app and supervises the complete local chain:

```text
小爪 UI -> MoonPet bridge -> MoonClaw semantic tool choice -> MoonGate
                |
                +-> validated read-only query -> PostgreSQL helper/cache
                                                |
                                                +-> versioned MoonBook projection
```

Equivalent structured questions share a canonical cache key containing the
dataset fingerprint, normalized query, language, keeper-skill hash, and typed
tool-contract version. Cached answers use only the AI-selected catalog/map
scope, never transient UI selection text. A
single-flight guard coalesces simultaneous misses, while a stateless keeper pool
bounds concurrent MoonClaw work without sharing user conversation history.

Sibling checkouts are discovered at `../moongate` and `../moonclaw`. MoonGate
starts on `http://127.0.0.1:15721` with `deepseek-v4-flash`, publishes live suite
discovery for this book, and MoonClaw starts on `http://127.0.0.1:18123`.
The isolated PostgreSQL cluster defaults to `127.0.0.1:15432` with data under
`.tmp/moonbook-db/`. The bridge is healthy only after PostgreSQL, MoonGate, and
MoonClaw pass their checks and the selected model appears on MoonGate's live
catalog. Processes started by the command are stopped together when it exits;
already-running healthy local dependencies are reused.

Optional configuration:

```sh
MOONPROP_PET_PORT=4178 \
MOONPROP_MOONGATE_ROOT=/path/to/moongate \
MOONPROP_MOONCLAW_ROOT=/path/to/moonclaw \
MOONPROP_MOONGATE_PORT=15721 \
MOONPROP_MOONGATE_MODEL=deepseek-v4-flash \
MOONPROP_MOONCLAW_GATEWAY_PORT=18123 \
MOONPROP_MOONCLAW_QUERY_TIMEOUT_MS=150000 \
MOONPROP_MOONCLAW_GATEWAY_URL=http://127.0.0.1:18123 \
MOONPROP_MOONCLAW_GATEWAY_TOKEN=... \
MOONPROP_DATABASE_URL=postgresql://127.0.0.1:15432/moonprop \
MOONPROP_KEEPER_POOL_SIZE=3 \
MOONPROP_KEEPER_CACHE_TTL_SECONDS=86400 \
tools/moonpet/run.sh build
```

Startup logs are written under `.tmp/moonpet/`. PostgreSQL remains a rebuildable
projection, MoonGate remains the model router, and MoonClaw remains the bounded
agent executor. None is treated as the canonical owner of MoonBook data.
