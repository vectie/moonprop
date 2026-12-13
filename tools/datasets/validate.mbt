///|
fn number(value : Json) -> Double? {
  match value {
    Number(n, ..) if n.is_finite() => Some(n)
    _ => None
  }
}

///|
fn coordinate(point : Json, beijing~ : Bool = false) -> Bool {
  guard point is [y, x] && number(y) is Some(lat) && number(x) is Some(lng) else {
    return false
  }
  !beijing || (lat >= 39.4 && lat <= 41.1 && lng >= 115.4 && lng <= 117.6)
}

///|
fn entities(data : Json) -> Array[Json] {
  @rt.array(data, "systems") + @rt.array(data, "lakes")
}

///|
fn parts(item : Json) -> Array[Json] {
  if item is { "paths": Array(paths), .. } {
    paths
  } else {
    @rt.array(item, "polys")
  }
}

///|
fn items_by_id(items : Array[Json]) -> Map[String, Json] {
  let result : Map[String, Json] = Map([])
  for item in items {
    result[@rt.text(item, "id")] = item
  }
  result
}

///|
fn validate_water(data : Json) -> Json {
  let errors : Array[String] = []
  for key in ["systems", "lakes"] {
    if !(@rt.get(data, key) is Array(_)) {
      errors.push(key + " must be an array")
    }
  }
  if !(@rt.get(data, "categories") is Object(_)) {
    errors.push("categories must be an object")
  }
  if !errors.is_empty() {
    return { "valid": false, "errors": Json(errors) }
  }
  let all = entities(data)
  let ids : Set[String] = Set([])
  for item in all {
    let id = @rt.text(item, "id")
    if !@rt.matches(id, "^[A-Za-z0-9_-]+$") {
      errors.push("unsafe or missing entity id: " + id)
    }
    if ids.contains(id) {
      errors.push("duplicate entity id: " + id)
    }
    ids.insert(id)
  }
  let mut points = 0
  let mut unlocated = 0
  let mut approximate = 0
  for item in all {
    let id = @rt.text(item, "id")
    if item is { "approx": true, .. } {
      approximate += 1
    }
    for link in @rt.array(item, "inflows") {
      if !ids.contains(@rt.value_text(link)) {
        errors.push(id + ": missing inflow reference " + @rt.value_text(link))
      }
    }
    for i, part in parts(item) {
      guard part is Array(path) && path.length() >= 2 else {
        errors.push("\{id}: geometry part \{i} is too short")
        continue
      }
      points += path.length()
      for j, p in path {
        if !coordinate(p) {
          errors.push(
            "\{id}: geometry \{i}/\{j}: expected [latitude, longitude]",
          )
        }
      }
    }
    if !coordinate(@rt.get(item, "label")) {
      errors.push(id + ": label: expected [latitude, longitude]")
    }
    for kind in ["source", "recharge"] {
      for mark in @rt.array(item, kind + "s") {
        let p = @rt.get(mark, "loc")
        if p is [] {
          unlocated += 1
        } else if !coordinate(p) {
          errors.push(
            id +
            ": " +
            kind +
            " " +
            @rt.text(mark, "name") +
            ": expected [latitude, longitude]",
          )
        }
      }
    }
  }
  let visiting : Set[String] = Set([])
  let visited : Set[String] = Set([])
  let lookup = items_by_id(all)
  fn visit(id : String, path : Array[String]) -> Unit {
    if visiting.contains(id) {
      errors.push("inflow cycle: " + [..path, id].join(" -> "))
      return
    }
    if visited.contains(id) {
      return
    }
    visiting.insert(id)
    if lookup.get(id) is Some(item) {
      for link in @rt.array(item, "inflows") {
        visit(@rt.value_text(link), [..path, id])
      }
    }
    visiting.remove(id)
    visited.insert(id)
  }
  for id in ids {
    visit(id, [])
  }
  {
    "valid": errors.is_empty(),
    "errors": Json(errors),
    "entity_count": all.length(),
    "system_count": @rt.array(data, "systems").length(),
    "lake_count": @rt.array(data, "lakes").length(),
    "geometry_point_count": points,
    "approximate_count": approximate,
    "unlocated_mark_count": unlocated,
  }
}

///|
fn validate_properties(data : Json) -> Json {
  let errors : Array[String] = []
  if @rt.text(data, "dataset_id") != "moonprop.real-estate.beijing-new-homes" {
    errors.push("unexpected dataset_id")
  }
  if @rt.text(data, "version") != "1.4.0" {
    errors.push("unexpected version")
  }
  guard data is { "projects": Array(projects), .. } else {
    return {
      "valid": false,
      "errors": Json([..errors, "projects must be an array"]),
    }
  }
  let ids : Set[String] = Set([])
  let names : Set[String] = Set([])
  let districts : Set[String] = Set([])
  let counts = { "partially-verified": 0, "unverified": 0, "conflicted": 0 }
  let mut matches = 0
  let mut pois = 0
  let mut ambiguous = 0
  for item in projects {
    fn field(key : String) -> String {
      @rt.text(item, key)
    }
    let id = field("id")
    let name = field("name")
    if !@rt.matches(id, "^[a-z0-9-]+$") {
      errors.push("unsafe or missing project id: " + id)
    }
    if ids.contains(id) {
      errors.push("duplicate project id: " + id)
    }
    if names.contains(name) {
      errors.push("duplicate project name: " + name)
    }
    ids.insert(id)
    names.insert(name)
    districts.insert(field("district"))
    if field("developer").is_empty() || field("display_name").is_empty() {
      errors.push(id + ": missing developer/display name")
    }
    for
      keys in [
        ("price_min_wan_sqm", "price_max_wan_sqm"),
        ("area_min_sqm", "area_max_sqm"),
        ("total_min_wan", "total_max_wan"),
      ] {
      let (lo, hi) = keys
      guard number(@rt.get(item, lo)) is Some(a) &&
        number(@rt.get(item, hi)) is Some(b) else {
        errors.push("\{id}: invalid \{lo}/\{hi}")
        continue
      }
      if a > b {
        errors.push("\{id}: \{lo} exceeds \{hi}")
      }
    }
    if number(@rt.get(item, "area_max_sqm")).unwrap_or(0) >= 100 &&
      number(@rt.get(item, "total_min_wan")).unwrap_or(1001) <= 1000 {
      matches += 1
    }
    if !coordinate(@rt.get(item, "location"), beijing=true) {
      errors.push(id + ": invalid Beijing location")
    }
    if !@rt.matches(
        field("location_precision"),
        "^baidu-(poi-center|sales-center|ambiguous-poi)-converted-wgs84$",
      ) {
      errors.push(
        id + ": location precision must be an explicit Baidu-derived class",
      )
    }
    if field("location_source") == "Baidu Maps POI" {
      pois += 1
    }
    if field("location_match") is ("conflicting-address" | "related-name") {
      ambiguous += 1
    }
    if field("address").is_empty() ||
      field("location_source") != "Baidu Maps POI" {
      errors.push(id + ": missing Baidu POI address/source")
    }
    if !@rt.matches(field("baidu_uid"), "^[a-f0-9]{24}$") {
      errors.push(id + ": invalid Baidu UID")
    }
    if !coordinate(@rt.get(item, "baidu_bd09mc")) {
      errors.push(id + ": invalid source BD09MC coordinate")
    }
    if field("cover_precision") != "visual-radius-not-parcel-boundary" ||
      !(number(@rt.get(item, "cover_radius_m")) is Some(n) && n.floor() == n) {
      errors.push(id + ": invalid visual cover boundary")
    }
    let status = field("verification_status")
    if counts.contains(status) {
      counts[status] = counts[status] + 1
    } else {
      errors.push(id + ": invalid verification status")
    }
    if !(item is { "dossier": { "format_version": "1.0", .. }, .. }) {
      errors.push(id + ": missing versioned property dossier")
    }
  }
  {
    "valid": errors.is_empty(),
    "errors": Json(errors),
    "project_count": projects.length(),
    "district_count": districts.length(),
    "status_counts": Json(counts),
    "default_filter_matches": matches,
    "baidu_poi_count": pois,
    "ambiguous_location_count": ambiguous,
  }
}

///|
fn validate_resale(data : Json, locations : Json) -> Json {
  let errors : Array[String] = []
  let mapped = @rt.array(locations, "locations")
  let lookup = items_by_id(mapped)
  let ids : Set[String] = Set([])
  for row in @rt.array(data, "communities") {
    let id = @rt.text(row, "id")
    if ids.contains(id) {
      errors.push("duplicate community: " + id)
    }
    ids.insert(id)
    if !(row is { "qualifying_completion_years": Array(years), .. } &&
      years.iter().all(y => number(y).unwrap_or(0) >= 2016)) {
      errors.push(id + ": qualifying year before 2016")
    }
    if !(row is { "excluded_completion_years": Array(years), .. } &&
      years.iter().all(y => number(y).unwrap_or(2016) < 2016)) {
      errors.push(id + ": excluded year is not before 2016")
    }
    guard lookup.get(id) is Some(point) else {
      errors.push(id + ": missing map location")
      continue
    }
    if !coordinate(@rt.get(point, "location"), beijing=true) {
      errors.push(id + ": invalid Beijing map location")
    }
  }
  for id, _ in lookup {
    if !ids.contains(id) {
      errors.push(id + ": orphan map location")
    }
  }
  let approximate = mapped
    .iter()
    .filter(row => {
      !(@rt.text(row, "location_precision")
      is ("community-poi" | "community-area-centroid" | "address-point"))
    })
    .count()
  {
    "valid": errors.is_empty(),
    "errors": Json(errors),
    "community_count": ids.length(),
    "mapped_count": lookup.length(),
    "approximate_count": approximate,
  }
}
