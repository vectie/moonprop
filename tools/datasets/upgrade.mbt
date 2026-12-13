///|
let poi_path : String = PROPERTY + "baidu-poi-verification.json"

///|
let coordinates_path : String = PROPERTY + "baidu-uid-coordinates.json"

///|
const TRANSFORM = "BD09MC → BD-09 → GCJ-02 → WGS84"

///|
const COVER = "visual-radius-not-parcel-boundary"

///|
fn location_fields(
  poi : Json,
  point : Json,
  location : Json,
  date : Json,
) -> Json {
  let precision = match @rt.text(poi, "match_quality") {
    "sales-center" => "baidu-sales-center-converted-wgs84"
    "related-name" | "conflicting-address" =>
      "baidu-ambiguous-poi-converted-wgs84"
    _ => "baidu-poi-center-converted-wgs84"
  }
  {
    "location": location,
    "location_precision": precision,
    "address": @rt.get(poi, "address"),
    "location_match": @rt.get(poi, "match_quality"),
    "location_source": "Baidu Maps POI",
    "location_checked_at": date,
    "baidu_uid": @rt.get(poi, "baidu_uid"),
    "baidu_url": @rt.get(poi, "url"),
    "baidu_bd09mc": point,
    "coordinate_conversion": TRANSFORM,
    "cover_radius_m": 180,
    "cover_precision": COVER,
  }
}

///|
fn enrich(data : Json, write : Bool) -> Json raise {
  let verification = @rt.load(poi_path)
  let lookup = items_by_id(@rt.array(verification, "records"))
  let coords = items_by_id(@rt.array(@rt.load(coordinates_path), "records"))
  let rows = @rt.array(data, "projects")
  guard rows.length() == lookup.length() && lookup.length() == coords.length() else {
    fail("Baidu verification/coordinate counts must match the project count")
  }
  let projects : Array[Json] = []
  let sample : Array[Json] = []
  let mut exact = 0
  let mut sales = 0
  let mut ambiguous = 0
  fn rounded(value : Double) -> Json raise {
    @json.parse(@rt.call(@rt.js(value), "toFixed", [@rt.js(6)]).to_string())
  }
  for row in rows {
    let id = @rt.text(row, "id")
    guard lookup.get(id) is Some(poi) else {
      fail("missing Baidu POI record for " + id)
    }
    guard coords.get(id) is Some(point) &&
      @rt.get(point, "baidu_uid") == @rt.get(poi, "baidu_uid") &&
      point is { "bd09mc": [Number(x, ..), Number(y, ..)], .. } else {
      fail("missing or mismatched Baidu UID coordinate for " + id)
    }
    let wgs = @geodesy.baidu_to_wgs({ lat: y, lng: x, }, dataset=true)
    let location : Json = [rounded(wgs.lat), rounded(wgs.lng)]
    let fields = location_fields(
      poi,
      @rt.get(point, "bd09mc"),
      location,
      @rt.get(verification, "retrieved_at"),
    )
    projects.push(@rt.merge(row, fields))
    match @rt.text(poi, "match_quality") {
      "exact-name" | "normalized-name" => exact += 1
      "sales-center" => sales += 1
      "related-name" | "conflicting-address" => ambiguous += 1
      _ => ()
    }
    if sample.length() < 2 {
      sample.push({
        "id": id,
        "name": @rt.get(row, "name"),
        "location": location,
        "address": @rt.get(fields, "address"),
        "location_precision": @rt.get(fields, "location_precision"),
      })
    }
  }
  let next = @rt.merge(data, { "version": "1.4.0", "projects": Json(projects) })
  let hash = @rt.digest(next.stringify(indent=2) + "\n")
  let report : Json = {
    "project_count": rows.length(),
    "exact_or_normalized": exact,
    "sales_centers": sales,
    "ambiguous": ambiguous,
    "sha256": hash,
    "sample": Json(sample),
  }
  if !write {
    return report
  }
  let manifest = @rt.merge(@rt.load(PROPERTY + "manifest.json"), {
    "version": "1.4.0",
    "sha256": hash,
    "location_precision": "per-record Baidu POI-derived WGS84",
    "location_source": "Baidu selected UID result coordinate",
    "location_source_files": [poi_path, coordinates_path],
    "coordinate_conversion": TRANSFORM,
    "cover_precision": COVER,
    "entity_counts": { "projects": projects.length() },
  })
  @rt.save(PROPERTY + "data.json", next)
  @rt.save(PROPERTY + "manifest.json", manifest)
  @rt.merge(report, { "written": true })
}

///|
fn expansion(data : Json, write : Bool) -> Json raise {
  let current = @rt.array(data, "projects")
  guard current.length() == 22 && @rt.text(data, "version") == "1.2.0" else {
    fail(
      "expansion ingest expects canonical property dataset v1.2.0 with 22 projects",
    )
  }
  let packet = @rt.load("tools/property-data/expansion-v1.3.json")
  let added = @rt.array(packet, "projects")
  let pois = @rt.array(packet, "poiRecords")
  let by_id = items_by_id(pois)
  guard packet is { "revisions": Object(revisions), .. } else {
    fail("Missing expansion revisions")
  }
  let known = items_by_id(current)
  let projects = current.map(row => {
    @rt.merge(row, revisions.get(@rt.text(row, "id")).unwrap_or({}))
  })
  for project in added {
    let id = @rt.text(project, "id")
    guard !known.contains(id) && by_id.get(id) is Some(poi) else {
      fail("duplicate or missing expansion id: " + id)
    }
    projects.push(
      @rt.merge(
        project,
        location_fields(
          poi,
          @rt.get(poi, "bd09mc"),
          [39.9, 116.4],
          Json("2026-08-08"),
        ),
      ),
    )
  }
  let revised = Json(revisions.keys().to_array())
  let poi_packet = @rt.load(poi_path)
  let coords = @rt.load(coordinates_path)
  if !write {
    return {
      "next_version": "1.3.0",
      "existing": 22,
      "added": added.length(),
      "total": projects.length(),
      "revised": revised,
    }
  }
  let points : Array[Json] = [
    for p in pois => {
      {
        "id": @rt.get(p, "id"),
        "baidu_uid": @rt.get(p, "baidu_uid"),
        "bd09mc": @rt.get(p, "bd09mc"),
      }
    }
  ]
  @rt.save(
    PROPERTY + "data.json",
    @rt.merge(data, { "version": "1.3.0", "projects": Json(projects) }),
  )
  @rt.save(
    poi_path,
    @rt.merge(poi_packet, {
      "records": Json(@rt.array(poi_packet, "records") + pois),
    }),
  )
  @rt.save(
    coordinates_path,
    @rt.merge(coords, { "records": Json(@rt.array(coords, "records") + points) }),
  )
  {
    "written": true,
    "version": "1.3.0",
    "added": added.length(),
    "total": projects.length(),
    "revised": revised,
  }
}

///|
fn upgrade(command : String, data : Json, write : Bool) -> Json raise {
  if command == "enrich-locations" {
    return enrich(data, write)
  }
  if command == "ingest-expansion" {
    return expansion(data, write)
  }
  let rows = @rt.array(data, "projects")
  guard rows.length() == 34 && @rt.text(data, "version") == "1.3.0" else {
    fail(
      "dossier upgrade expects canonical property dataset v1.3.0 with 34 projects",
    )
  }
  let projects = rows.map(row => @rt.merge(row, { "dossier": dossier(row) }))
  let next = @rt.merge(data, { "version": "1.4.0", "projects": Json(projects) })
  let hash = @rt.digest(next.stringify(indent=2) + "\n")
  let report : Json = {
    "version": "1.4.0",
    "projects": projects.length(),
    "dossier_count": projects.length(),
    "sha256": hash,
  }
  if !write {
    return report
  }
  let manifest = @rt.load(PROPERTY + "manifest.json")
  let provenance = @rt.load(PROPERTY + "provenance.json")
  let registry = @rt.load("state/datasets.json")
  let schema = @rt.load("schemas/real-estate-project.v1.schema.json")
  let limits = @rt.array(provenance, "known_limits")
  limits.push(
    Json(
      "Version 1.4 dossier fields marked 待补/待核 are explicit research gaps, not missing values to infer.",
    ),
  )
  let datasets = @rt.array(registry, "datasets")
  guard datasets
    .iter()
    .any(row => @rt.get(row, "id") == @rt.get(data, "dataset_id")) else {
    fail("Missing property dataset registry entry")
  }
  let entries = datasets.map(row => {
    if @rt.get(row, "id") == @rt.get(data, "dataset_id") {
      @rt.merge(row, { "version": "1.4.0" })
    } else {
      row
    }
  })
  let fields = @rt.get(schema, "properties")
  let version = @rt.merge(@rt.get(fields, "version"), { "const": "1.4.0" })
  @rt.save(PROPERTY + "data.json", next)
  @rt.save(
    PROPERTY + "manifest.json",
    @rt.merge(manifest, { "version": "1.4.0", "sha256": hash }),
  )
  @rt.save(
    PROPERTY + "provenance.json",
    @rt.merge(provenance, { "version": "1.4.0", "known_limits": Json(limits) }),
  )
  @rt.save(
    "state/datasets.json",
    @rt.merge(registry, { "datasets": Json(entries) }),
  )
  @rt.save(
    "schemas/real-estate-project.v1.schema.json",
    @rt.merge(schema, {
      "properties": @rt.merge(fields, { "version": version }),
    }),
  )
  @rt.merge({ "written": true }, report)
}
