///|
const PROPERTY = "raw/domains/real-estate/beijing-new-homes/v1/"

///|
const WATER = "raw/domains/water/beijing-sixth-ring/v1/"

///|
const RESALE = "raw/domains/real-estate/beijing-resale-communities/v1/"

///|
fn downstream(all : Array[Json], id : String) -> Array[String] {
  [
    for row in all if @rt.array(row, "inflows").contains(Json(id)) => {
      @rt.text(row, "id")
    }
  ]
}

///|
fn upstream(lookup : Map[String, Json], id : String) -> Array[String] {
  let stack = [id]
  let seen : Set[String] = Set([])
  let order : Array[String] = []
  while stack.pop() is Some(current) {
    if seen.contains(current) {
      continue
    }
    seen.insert(current)
    order.push(current)
    if lookup.get(current) is Some(item) {
      for link in @rt.array(item, "inflows") {
        stack.push(@rt.value_text(link))
      }
    }
  }
  order
}

///|
fn query_data(data : Json, query : String, water : Bool) -> Json raise {
  guard !query.is_empty() else {
    fail(
      if water {
        "query requires an entity ID or name"
      } else {
        "query requires a project, district, or submarket"
      },
    )
  }
  let needle = query.to_lower()
  let all = if water { entities(data) } else { @rt.array(data, "projects") }
  let lookup = items_by_id(all)
  let fields = if water {
    ["id", "name"]
  } else {
    ["id", "name", "district", "submarket"]
  }
  let matches : Array[Json] = []
  for item in all {
    if !fields
      .iter()
      .any(key => @rt.text(item, key).to_lower().contains(needle)) {
      continue
    }
    let id = @rt.text(item, "id")
    matches.push(
      if water {
        @rt.merge(item, {
          "upstream_entity_ids": Json(upstream(lookup, id)),
          "downstream_entity_ids": Json(downstream(all, id)),
        })
      } else {
        item
      },
    )
  }
  { "query": query, "matches": Json(matches) }
}

///|
fn resale_action(command : String) -> Json raise {
  let data = @rt.load(RESALE + "data.json")
  let records = @rt.array(data, "communities")
  let locations = @rt.load(RESALE + "map-locations.json")
  let report = validate_resale(data, locations)
  if command == "validate" {
    if !(report is { "valid": true, .. }) {
      @rt.exit_code(1)
    }
    return report
  }
  guard report
    is {
      "valid": true,
      "mapped_count": mapped,
      "approximate_count": approx,
      ..
    } else {
    fail(@rt.array(report, "errors").map(@rt.value_text).join("\n"))
  }
  match command {
    "enrich" => {
      let lookup = items_by_id(@rt.array(locations, "locations"))
      let system = @rt.get(locations, "coordinate_system")
      let items = records.map(row => {
        @rt.merge(@rt.merge(row, lookup[@rt.text(row, "id")]), {
          "location_checked_at": @rt.get(locations, "captured_at"),
          "coordinate_system": system,
        })
      })
      let next = @rt.merge(data, { "communities": Json(items) })
      let hash = @rt.digest(next.stringify(indent=2) + "\n")
      let manifest = @rt.merge(@rt.load(RESALE + "manifest.json"), {
        "sha256": hash,
        "application_projections": ["public/resaledata.json"],
        "location_coverage": {
          "mapped_communities": mapped,
          "approximate_points": approx,
          "coordinate_system": system,
          "boundary": @rt.get(locations, "use_boundary"),
        },
      })
      @rt.save(RESALE + "data.json", next)
      @rt.save(RESALE + "manifest.json", manifest)
      { "enriched": mapped, "sha256": hash }
    }
    "sync-app" => {
      guard records.iter().all(c => c is { "location": Array(_), .. }) else {
        fail("canonical data is not enriched; run enrich first")
      }
      let items = records.map(row => {
        @rt.merge(row, { "address": @rt.text(row, "address") })
      })
      @rt.save(
        "public/resaledata.json",
        @rt.merge(data, { "communities": Json(items) }),
      )
      {
        "projection": "public/resaledata.json",
        "communities": records.length(),
      }
    }
    _ => fail("unknown command: " + command)
  }
}

///|
fn dataset_action(args : Array[String]) -> Json raise {
  if args is ["chronicle", .. rest] {
    return chronology(rest.to_owned())
  }
  if args is ["semiconductors", .. rest] {
    return chip_action(rest.to_owned())
  }
  if args is ["industry", .. rest] {
    return industry_action(rest.to_owned())
  }
  guard args is [domain, .. rest] && domain is ("water" | "property" | "resale") else {
    fail("Choose water, property or resale")
  }
  let command = rest
    .get(0)
    .unwrap_or(if domain == "resale" { "validate" } else { "summary" })
  if domain == "resale" {
    return resale_action(command)
  }
  let water = domain == "water"
  let directory = if water { WATER } else { PROPERTY }
  let original = @rt.read(directory + "data.json")
  let data = @json.parse(original)
  if domain == "property" &&
    command is ("enrich-locations" | "ingest-expansion" | "add-dossiers") {
    return upgrade(command, data, args.contains("--write"))
  }
  let manifest = @rt.load(directory + "manifest.json")
  let projection = "public/" + domain + "data.json"
  let hash = @rt.digest(original)
  let same = hash == @rt.text(manifest, "sha256")
  let projected = try @rt.digest(@rt.read(projection)) == hash catch {
    _ => false
  }
  let result = if water {
    validate_water(data)
  } else {
    validate_properties(data)
  }
  let report = @rt.merge(result, {
    "canonical_sha256": hash,
    "manifest_sha256_matches": same,
    "app_projection_in_sync": projected,
  })
  let valid = same && report is { "valid": true, .. }
  match command {
    "validate" => {
      if !valid {
        @rt.exit_code(1)
      }
      report
    }
    "summary" =>
      @rt.merge(
        {
          "dataset_id": @rt.get(manifest, "dataset_id"),
          "version": @rt.get(manifest, "version"),
          "review_status": @rt.get(manifest, "review_status"),
        },
        report,
      )
    "query" => query_data(data, args[2:].to_owned().join(" "), water)
    "sync-app" | "materialize" => {
      guard valid else {
        fail("canonical dataset is invalid or does not match its manifest")
      }
      if command == "materialize" {
        return materialize(domain, data)
      }
      @rt.write(projection, original)
      {
        "synced": true,
        "from": directory + "data.json",
        "to": projection,
        "sha256": hash,
      }
    }
    _ => fail("unknown command: " + command)
  }
}

///|
fn main {
  println(dataset_action(@rt.args()).stringify(indent=2)) catch {
    err => @rt.reject(err)
  }
}
