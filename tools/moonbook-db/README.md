# MoonBook PostgreSQL projection

PostgreSQL is a rebuildable query projection. Canonical truth remains in the
versioned files registered by `state/datasets.json`.

```sh
npm install --prefix tools/moonbook-db
tools/moonbook-db/run.sh bootstrap
tools/moonbook-db/run.sh query-properties 北京城建
tools/moonbook-db/run.sh query-water 清河
tools/moonbook-db/run.sh query-resale 海淀
tools/moonbook-db/run.sh status
tools/moonbook-db/run.sh stop
```

`tools/water-map/run.sh pet` manages the isolated PostgreSQL cluster together
with MoonGate, MoonClaw, and the MoonPet bridge. Override the default local
connection with `MOONPROP_DATABASE_URL` when using a separately managed server.
