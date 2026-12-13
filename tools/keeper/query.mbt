///|
fn stable_json(data : Json) -> String {
  match data {
    Array(items) => "[" + items.map(stable_json).join(",") + "]"
    Object(obj) => {
      let keys = obj.keys().to_array()
      keys.sort()
      "{" +
      keys
      .map(key => Json(key).stringify() + ":" + stable_json(obj[key]))
      .join(",") +
      "}"
    }
    _ => data.stringify()
  }
}

///|
fn cache_key(
  fingerprint : String,
  query : Json,
  language : String,
  policy : String,
) -> String {
  @rt.digest(
    stable_json({
      "fingerprint": fingerprint,
      "language": language,
      "policy_version": policy,
      "query": query,
    }),
  )
}

///|
fn pick(row : Json, keys : Array[String]) -> Json {
  let output : Map[String, Json] = Map([])
  for key in keys {
    output[key] = @rt.get(row, key)
  }
  Json(output)
}

///|
fn evidence_match(domain : String, row : Json) -> Json {
  let canonical = @rt.get(row, "canonical_path")
  let wiki = @rt.get(row, "wiki_path")
  match domain {
    "property" => {
      let kind = if row is { "direct_name_match": true, .. } {
        "name"
      } else if row is { "developer_match": true, .. } {
        "developer"
      } else {
        "location"
      }
      let details = pick(row, [
        "developer", "developer_parts", "district", "submarket", "verification_status",
        "verification_note",
      ])
      @rt.merge(
        @rt.merge(
          {
            "id": @rt.get(row, "project_id"),
            "name": @rt.get(row, "display_name"),
          },
          details,
        ),
        {
          "match": kind,
          "joint_development": @rt.array(row, "developer_parts").length() > 1,
          "citations": [canonical, wiki],
        },
      )
    }
    "water" =>
      @rt.merge(
        @rt.merge(
          { "id": @rt.get(row, "entity_id") },
          pick(row, [
            "name", "entity_kind", "category", "approximate", "inflows", "outflow",
          ]),
        ),
        { "citations": [canonical, wiki] },
      )
    _ =>
      @rt.merge(
        @rt.merge(
          { "id": @rt.get(row, "community_id") },
          pick(row, ["name", "district", "submarket", "evidence_status"]),
        ),
        { "citations": [canonical] },
      )
  }
}

///|
async fn query_keeper(query : Json) -> Json {
  guard query is { "operation": "count" | "list", "domain": String(domain), .. } else {
    fail("unsupported structured keeper query")
  }
  fn filter(key : String) -> Json {
    Json(@rt.text(query, key).trim().to_owned())
  }
  let term = filter("text")
  let district = filter("district")
  let submarket = filter("submarket")
  let (statement, values, dataset_id, source, boundary) = match domain {
    "property" =>
      (
        sql_properties,
        [term, district, submarket, filter("developer")],
        "moonprop.real-estate.beijing-new-homes",
        "wiki/entities/property/index.md",
        "Database rows are a rebuildable projection of review-gated canonical MoonBook data, not live availability or recommendations.",
      )
    "water" =>
      (
        sql_water,
        [term, @rt.get(query, "entity_kind")],
        "moonprop.water.beijing-sixth-ring",
        "wiki/entities/water/index.md",
        "Water rows include approximate and source-level-review-gated records; they are not engineering survey data.",
      )
    "resale" =>
      (
        sql_resale,
        [term, district, submarket],
        "moonprop.real-estate.beijing-resale-communities",
        "wiki/sources/beijing-resale-community-candidates.md",
        "Resale community rows are non-exhaustive, review-gated map candidates and do not establish building-level eligibility or listings.",
      )
    _ => fail("unsupported structured keeper query domain")
  }
  let matches = rows(pool(), statement, values~).map(row => {
    evidence_match(domain, row)
  })
  let descriptor = first(pool(), sql_active, values=[Json(dataset_id)])
  let dataset = if descriptor == @json.null {
    @json.null
  } else {
    @rt.merge(
      { "id": @rt.get(descriptor, "dataset_id") },
      pick(descriptor, ["version", "sha256", "review_status", "canonical_path"]),
    )
  }
  let citations : Array[String] = []
  fn cite(s : String) {
    if !s.is_empty() && !citations.contains(s) {
      citations.push(s)
    }
  }
  cite(@rt.text(dataset, "canonical_path"))
  cite(source)
  for entry in matches {
    for link in @rt.array(entry, "citations") {
      cite(@rt.value_text(link))
    }
  }
  let result : Json = if domain == "property" {
    let named = matches
      .iter()
      .filter(row => row is { "match": "name", .. })
      .count()
    let joint = matches
      .iter()
      .filter(row => row is { "joint_development": true, .. })
      .count()
    {
      "count": matches.length(),
      "directly_named_count": named,
      "joint_development_count": joint,
      "matches": Json(matches),
    }
  } else {
    { "count": matches.length(), "matches": Json(matches) }
  }
  {
    "protocol": "moonbook.keeper-evidence.v1",
    "query": query,
    "dataset": dataset,
    "result": result,
    "evidence_boundary": boundary,
    "citations": Json(citations),
  }
}

///|
async fn database_action(args : Array[String]) -> Json {
  let command = args.get(0).unwrap_or("status")
  match command {
    "migrate" => { "migrated": Json(migrate()), "database": database_url() }
    "sync" => sync_db()
    "status" => { "ok": database_ready(), "database": database_url() }
    "query-properties" | "query-water" | "query-resale" => {
      let domain = match command {
        "query-properties" => "property"
        "query-water" => "water"
        _ => "resale"
      }
      let query : Json = {
        "domain": domain,
        "operation": "count",
        "text": args[1:].to_owned().join(" "),
      }
      query_keeper(
        if domain == "water" {
          @rt.merge(query, { "entity_kind": null })
        } else {
          query
        },
      )
    }
    _ =>
      fail(
        "Choose migrate, sync, status, query-properties, query-water or query-resale.",
      )
  }
}
