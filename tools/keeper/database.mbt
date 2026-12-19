///|
fn env(key : String, fallback~ : String = "") -> String {
  match @env.get_env_var(key) {
    Some(s) if !s.is_empty() => s
    _ => fallback
  }
}

///|
fn bounded_env(
  key : String,
  min : Int32,
  max : Int32,
  fallback : Int32,
) -> Int32 {
  let value = @rt.call(@js.globalThis, "Number", [
    @rt.js(env(key, fallback=fallback.to_string())),
  ])
  let n : Double = value.cast()
  if n >= min.to_double() && n <= max.to_double() && n.floor() == n {
    n.to_int()
  } else {
    fallback
  }
}

///|
fn database_url() -> String {
  env("MOONPROP_DATABASE_URL", fallback="postgresql://127.0.0.1:15432/moonprop")
  .trim()
  .to_owned()
}

///|
let connection : Ref[@js.Value?] = Ref(None)

///|
fn pool() -> @js.Value raise {
  if connection.val is Some(db) {
    return db
  }
  let config = @rt.call(@rt.builtin("path"), "resolve", [
    @rt.js("tools/moonbook-db/package.json"),
  ])
  let require_module = @rt.call(@rt.builtin("module"), "createRequire", [config])
  let pg : @js.Value = @js.Error_::wrap(() => require_module.apply(["pg"]))
  let settings = @rt.options({
    "connectionString": database_url(),
    "max": bounded_env("MOONPROP_DATABASE_POOL_SIZE", 1, 32, 6),
    "idleTimeoutMillis": 30000,
    "connectionTimeoutMillis": 2000,
    "application_name": "moonprop-moonbook-keeper",
  })
  let db : @js.Value = @js.Error_::wrap(() => {
    pg.new_with_string("Pool", [settings])
  })
  connection.val = Some(db)
  db
}

///|
async fn await_call(
  obj : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  let promise : @js.Promise[@js.Value] = @rt.checked(obj, key, args).cast()
  promise.wait()
}

///|
async fn close_database() -> Unit {
  if connection.val is Some(db) {
    connection.val = None
    ignore(await_call(db, "end", []))
  }
}

///|
async fn rows(
  client : @js.Value,
  statement : String,
  values~ : Array[Json] = [],
) -> Array[Json] {
  let response = await_call(client, "query", [
    @rt.js(statement),
    @rt.options(Json(values)),
  ])
  let list = @rt.prop(response, "rows")
  if list.is_undefined() {
    return []
  }
  match @rt.json(list) {
    Array(values) => values
    _ => []
  }
}

///|
async fn first(
  client : @js.Value,
  statement : String,
  values~ : Array[Json] = [],
) -> Json {
  rows(client, statement, values~).get(0).unwrap_or(@json.null)
}

///|
async fn database_ready() -> Bool noraise {
  try (
    first(
      pool(),
      "SELECT EXISTS (SELECT 1 FROM information_schema.schemata WHERE schema_name = 'moonbook') AS migrated",
    )
    is { "migrated": true, .. }
  ) catch {
    _ => false
  }
}

///|
async fn transaction(work : async (@js.Value) -> Unit) -> Unit {
  let client = await_call(pool(), "connect", [])
  defer @rt.invoke(client, "release", [])
  ignore(rows(client, "BEGIN"))
  errdefer @async.protect_from_cancel(() => ignore(rows(client, "ROLLBACK")))
  work(client)
  ignore(rows(client, "COMMIT"))
}

///|
async fn migrate() -> Array[String] {
  let root = "tools/moonbook-db/schema/"
  let names : FixedArray[String] = @rt.checked(
    @rt.builtin("fs"),
    "readdirSync",
    [@rt.js(root)],
  ).cast()
  let files = [ for name in names if name.has_suffix(".sql") => name ]
  files.sort()
  for name in files {
    let version = name[:name.length() - 4].to_owned()
    let exists = first(
      pool(),
      "SELECT to_regclass('moonbook.schema_migration') AS table_name",
    )
    if exists is { "table_name": String(_), .. } &&
      !rows(
        pool(),
        "SELECT 1 FROM moonbook.schema_migration WHERE version = $1",
        values=[Json(version)],
      ).is_empty() {
      continue
    }
    transaction(async fn(client) {
      ignore(rows(client, @rt.read(root + name)))
      ignore(
        rows(
          client,
          "INSERT INTO moonbook.schema_migration (version) VALUES ($1) ON CONFLICT DO NOTHING",
          values=[Json(version)],
        ),
      )
    })
  }
  files
}

///|
fn developer_parts(name : String) -> Array[String] {
  let parts = StringBuilder()
  for c in name {
    if c is ('×' | 'x' | 'X' | '、' | ',' | '，' | '&' | '＆' | '/' | '+') {
      parts.write_char('×')
    } else {
      parts.write_char(c)
    }
  }
  parts
  .to_string()
  .split("×")
  .map(part => part.trim().to_owned())
  .filter(s => !s.is_empty())
  .to_array()
}

///|
fn row_values(data : Json, keys : Array[String]) -> Array[Json] {
  keys.map(key => @rt.get(data, key))
}

///|
async fn sync_dataset(client : @js.Value, entry : Json) -> Json {
  let manifest = @rt.load(@rt.text(entry, "manifest"))
  let canonical = @rt.get(manifest, "canonical_path")
  let original = @rt.read(@rt.value_text(canonical))
  let hash = @rt.digest(original)
  let id = @rt.get(manifest, "dataset_id")
  let version = @rt.get(manifest, "version")
  if hash != @rt.text(manifest, "sha256") {
    return {
      "dataset_id": id,
      "version": version,
      "skipped": true,
      "reason": "canonical_sha256_mismatch",
      "expected_sha256": @rt.get(manifest, "sha256"),
      "actual_sha256": hash,
    }
  }
  let data = @json.parse(original)
  let count = match data {
    { "edges": Array(items), .. }
    | { "projects": Array(items), .. }
    | { "communities": Array(items), .. } => items.length()
    _ => @rt.array(data, "systems").length() + @rt.array(data, "lakes").length()
  }
  ignore(
    rows(
      client,
      "UPDATE moonbook.dataset_projection SET is_active = false WHERE dataset_id = $1",
      values=[id],
    ),
  )
  ignore(
    rows(client, sql_upsert_dataset, values=[
      id,
      version,
      @rt.get(manifest, "domain"),
      Json(hash),
      @rt.get(manifest, "review_status"),
      canonical,
      Json(count),
      Json(manifest.stringify()),
    ]),
  )
  let key = [id, version]
  if data is { "projects": Array(projects), .. } {
    ignore(
      rows(
        client,
        "DELETE FROM moonbook.property_project WHERE dataset_id = $1 AND dataset_version = $2",
        values=key,
      ),
    )
    for p in projects {
      let point = @rt.array(p, "location")
      let columns = row_values(p, [
        "district", "submarket", "price_min_wan_sqm", "price_max_wan_sqm", "area_min_sqm",
        "area_max_sqm", "total_min_wan", "total_max_wan", "verification_status",
      ])
      let values = [
        ..key,
        ..row_values(p, ["id", "name", "display_name", "developer"]),
        Json(developer_parts(@rt.text(p, "developer"))),
        ..columns,
        Json(@rt.text(p, "verification_note")),
        point.get(0).unwrap_or(@json.null),
        point.get(1).unwrap_or(@json.null),
        canonical,
        Json("wiki/entities/property/" + @rt.text(p, "id") + ".md"),
        Json(p.stringify()),
      ]
      ignore(rows(client, sql_insert_project, values~))
    }
  }
  if data is { "systems": Array(_), .. } || data is { "lakes": Array(_), .. } {
    ignore(
      rows(
        client,
        "DELETE FROM moonbook.water_entity WHERE dataset_id = $1 AND dataset_version = $2",
        values=key,
      ),
    )
    for kind in ["system", "lake"] {
      for item in @rt.array(data, kind + "s") {
        let name = @rt.text(item, "id")
        let out = @rt.text(item, "outflow")
        let values = [
          ..key,
          Json(name),
          Json(kind),
          @rt.get(item, "name"),
          Json(@rt.text(item, "cat")),
          Json(item is { "approx": true, .. }),
          Json(@rt.array(item, "inflows")),
          if out.is_empty() {
            @json.null
          } else {
            Json(out)
          },
          canonical,
          Json("wiki/entities/water/" + name + ".md"),
          Json(item.stringify()),
        ]
        ignore(rows(client, sql_insert_water, values~))
      }
    }
  }
  if data is { "communities": Array(communities), .. } {
    ignore(
      rows(
        client,
        "DELETE FROM moonbook.resale_community WHERE dataset_id = $1 AND dataset_version = $2",
        values=key,
      ),
    )
    for item in communities {
      let point = @rt.array(item, "location")
      let values = [
        ..key,
        ..row_values(item, [
          "id", "name", "district", "submarket", "evidence_status",
        ]),
        point.get(0).unwrap_or(@json.null),
        point.get(1).unwrap_or(@json.null),
        canonical,
        Json("wiki/entities/resale/" + @rt.text(item, "id") + ".md"),
        Json(item.stringify()),
      ]
      ignore(rows(client, sql_insert_resale, values~))
    }
  }
  { "dataset_id": id, "version": version, "records": count }
}

///|
async fn sync_db() -> Json {
  ignore(migrate())
  let registry = @rt.load("state/datasets.json")
  let datasets : Array[Json] = []
  transaction(async fn(client) {
    ignore(
      rows(
        client, "SELECT pg_advisory_xact_lock(hashtext('moonprop-moonbook-sync'))",
      ),
    )
    for entry in @rt.array(registry, "datasets") {
      if entry is { "canonical": true, .. } {
        datasets.push(sync_dataset(client, entry))
      }
    }
    ignore(
      rows(client, "DELETE FROM moonbook.query_cache WHERE expires_at <= now()"),
    )
  })
  { "synced": Json(datasets) }
}
