///|
fn status(row : Json) -> String {
  let s = @rt.text(row, "verification_status")
  if s == "partially-verified" {
    "partially verified"
  } else {
    s
  }
}

///|
fn meta(
  domain : String,
  title : String,
  summary : String,
  tags : String,
) -> String {
  fn quote(s : String) -> String {
    s
    .replace_all(old="\\", new="\\\\")
    .replace_all(old="\"", new="\\\"")
    .replace_all(old="\n", new=" ")
  }
  let quality = if domain == "water" {
    "not-source"
  } else {
    "attributed-claims"
  }
  let lines = [
    "---",
    "moonbook_type: entity",
    "title: \"" + quote(title) + "\"",
    "summary: \"" + quote(summary) + "\"",
    "review_status: pending-review",
    "source_quality: " + quality,
    "tags: [" + tags + "]",
    "updated_at: 2026-08-08",
    "---",
    "",
    "<!-- generated: moonprop-" + domain + "-data-tool -->",
    "",
  ]
  lines.join("\n")
}

///|
fn property_page(row : Json) -> String {
  fn field(key : String) -> String {
    @rt.text(row, key)
  }
  let dossier = @rt.get(row, "dossier")
  let location = @rt.array(row, "location")
  let sections = @rt.array(row, "source_sections")
    .map(@rt.value_text)
    .join(", ")
  fn facts(title : String, key : String) -> String {
    "## " +
    title +
    "\n\n" +
    @rt.array(dossier, key)
    .map(item => {
      "- " +
      @rt.text(item, "label") +
      ": " +
      @rt.text(item, "value") +
      " _[" +
      @rt.text(item, "evidence") +
      "]_"
    })
    .join("\n")
  }
  fn notes(title : String, key : String) -> String {
    "## " +
    title +
    "\n\n" +
    @rt.array(dossier, key).map(item => "- " + @rt.value_text(item)).join("\n")
  }
  let timeline = @rt.array(dossier, "timeline")
    .map(item => {
      "- " +
      @rt.text(item, "date") +
      " — **" +
      @rt.text(item, "event") +
      "**: " +
      @rt.text(item, "detail") +
      " _[" +
      @rt.text(item, "evidence") +
      "]_"
    })
    .join("\n")
  let header = meta(
    "property",
    field("name"),
    field("district") +
    " " +
    field("submarket") +
    " candidate with a structured review-gated dossier from dataset version 1.4.0",
    "entity, real-estate, new-home",
  )
  let page =
    $|# \{field("name")}
    $|
    $|- Project ID: `\{field("id")}`
    $|- Developer: \{field("developer")}
    $|- Display name: \{field("display_name")}
    $|- Normalized district: \{field("district")}
    $|- Submarket: \{field("submarket")}
    $|- Source table section(s): \{sections}
    $|- Evidence status: **\{status(row)}**
    $|- Snapshot date: 2026-08-08
    $|
    $|## Submitted market claims
    $|
    $|- Unit price: \{field("price_min_wan_sqm")}—\{field("price_max_wan_sqm")} 万元/㎡
    $|- Area range: \{field("area_min_sqm")}—\{field("area_max_sqm")}㎡
    $|- Total-price range: \{field("total_min_wan")}—\{field("total_max_wan")}万元
    $|- Claimed launch: \{field("claimed_launch")}
    $|- Claimed availability: \{field("claimed_status")}
    $|- Layout claim: \{field("layout_claim")}
    $|
    $|\{field("summary")}
    $|
    $|## Research dossier overview
    $|
    $|\{@rt.text(dossier,"overview")}
    $|
    $|\{facts("Project facts", "project_facts")}
    $|
    $|\{facts("Land and planning", "land_planning")}
    $|
    $|\{facts("Location and access", "location_access")}
    $|
    $|\{facts("Product and floorplans", "product")}
    $|
    $|## Timeline
    $|
    $|\{timeline}
    $|
    $|\{notes("Initial observations", "strengths")}
    $|
    $|\{notes("Risks and unresolved claims", "risks")}
    $|
    $|\{notes("Next verification steps", "next_checks")}
    $|
    $|## Verification state
    $|
    $|\{field("verification_note")}
    $|
    $|The market figures above are attributed claims, not a live offer. Confirm the
    $|project, permit, building, legal unit status, price, orientation, and contract
    $|terms before making a purchase decision.
    $|
    $|## Map location
    $|
    $|- Stored point: \{@rt.value_text(location[0])}, \{@rt.value_text(location[1])}
    $|- Baidu result: \{field("address")}
    $|- Baidu UID: `\{field("baidu_uid")}`
    $|- Match quality: \{field("location_match")}
    $|- Precision: \{field("location_precision")}
    $|- Conversion: \{field("coordinate_conversion")}
    $|- Glass cover: \{field("cover_radius_m")}m visual radius, not a cadastral parcel boundary
    $|- Distance/recommendation use: POI point may support orientation only; parcel, entrance, and route-distance use remain review-gated
    $|
    $|## Provenance
    $|
    $|- [Maintained dataset source page](../../sources/beijing-new-home-candidate-dataset.md)
    $|- Canonical record: `raw/domains/real-estate/beijing-new-homes/v1/data.json`
    $|- Dataset version: `1.4.0`
    $|
  header + page
}

///|
fn markdown(s : String) -> String {
  s.replace_all(old="\r", new="").trim().to_owned()
}

///|
fn marks(items : Array[Json]) -> String {
  if items.is_empty() {
    return "- None recorded.\n"
  }
  items
  .map(item => {
    let point = match @rt.array(item, "loc") {
      [y, x] => " (" + @rt.value_text(y) + ", " + @rt.value_text(x) + ")"
      _ => " (location not recorded)"
    }
    let tags : Array[String] = []
    if item is { "external": true, .. } {
      tags.push("outside Sixth Ring")
    }
    if item is { "virt": true, .. } {
      tags.push("illustrative location")
    }
    let suffix = if tags.is_empty() { "" } else { " — " + tags.join(", ") }
    let note = @rt.text(item, "note")
    "- **" +
    markdown(@rt.text(item, "name")) +
    "**" +
    point +
    suffix +
    (if note.is_empty() { "" } else { ": " + markdown(note) })
  })
  .join("\n") +
  "\n"
}

///|
fn water_page(
  row : Json,
  all : Array[Json],
  lookup : Map[String, Json],
) -> String {
  fn clean(key : String) -> String {
    markdown(@rt.text(row, key))
  }
  fn link(id : String) -> String {
    "- [" + markdown(@rt.text(lookup[id], "name")) + "](./" + id + ".md)"
  }
  let id = clean("id")
  let system = row is { "paths": Array(_), .. }
  let kind = if system { "water system" } else { "lake" }
  let header = meta(
    "water",
    @rt.text(row, "name"),
    kind + " " + id + " from moonprop.water.beijing-sixth-ring version 1.0.0",
    "entity, water",
  )
  let approx = if row is { "approx": true, .. } { "yes" } else { "no" }
  let inputs = @rt.array(row, "inflows")
  let outputs = downstream(all, id)
  let inflows = if inputs.is_empty() {
    "- None recorded."
  } else {
    inputs.map(value => link(@rt.value_text(value))).join("\n")
  }
  let down = if outputs.is_empty() {
    "- None recorded in this dataset."
  } else {
    outputs.map(link).join("\n")
  }
  let count = parts(row).fold(init=0, (sum, item) => {
    sum +
    (match item {
      Array(values) => values.length()
      _ => 0
    })
  })
  let length = if system {
    "- Declared map length: " + clean("km") + " km\n"
  } else {
    ""
  }
  let notes = if clean("notes").is_empty() {
    "No additional notes recorded."
  } else {
    clean("notes")
  }
  let page =
    $|# \{clean("name")}
    $|
    $|- Dataset entity ID: `\{clean("id")}`
    $|- Entity type: \{kind}
    $|- Category: `\{clean("cat")}`
    $|- Review posture: source-preserved; claim-level provenance pending
    $|- Approximate: \{approx}
    $|
    $|## Description
    $|
    $|\{clean("desc")}
    $|
    $|## Network relationships
    $|
    $|### Inflows
    $|
    $|\{inflows}
    $|
    $|### Direct downstream entities
    $|
    $|\{down}
    $|
    $|### Declared outflow
    $|
    $|\{clean("outflow")}
    $|
    $|## Sources
    $|
    $|\{marks(@rt.array(row,"sources"))}
    $|## Recharge points
    $|
    $|\{marks(@rt.array(row,"recharges"))}
    $|## Geometry
    $|
    $|- Geometry parts: \{parts(row).length()}
    $|- Geometry points: \{count}
    $|\{length}
    $|## Notes
    $|
    $|\{notes}
    $|
    $|## Provenance
    $|
    $|- [Maintained dataset source page](../../sources/beijing-sixth-ring-water-dataset.md)
    $|- Canonical record: `raw/domains/water/beijing-sixth-ring/v1/data.json`
    $|- Dataset version: `1.0.0`
    $|
  header + page
}

///|
fn materialize(domain : String, data : Json) -> Json raise {
  let root = "wiki/entities/" + domain
  ignore(
    @rt.checked(@rt.builtin("fs"), "mkdirSync", [
      @rt.js(root),
      @rt.options({ "recursive": true }),
    ]),
  )
  fn publish(name : String, content : String) -> Unit raise {
    let path = root + "/" + name + ".md"
    if @rt.exists(path) &&
      !@rt.read(path).contains(
        "<!-- generated: moonprop-" + domain + "-data-tool -->",
      ) {
      fail("refusing to overwrite maintained page: " + path)
    }
    @rt.write(path, content)
  }
  let water = domain == "water"
  let all = if water { entities(data) } else { @rt.array(data, "projects") }
  let lookup = items_by_id(all)
  let groups : Map[String, Array[String]] = Map([])
  let labels = {
    "trunk": "Trunk rivers",
    "river": "Tributaries and rivers",
    "canal": "Canals",
    "moat": "Moats and historic waterways",
    "moat2": "Covered waterways",
    "ext": "External illustrative connections",
    "lake": "Lakes",
  }
  for row in all {
    let id = @rt.text(row, "id")
    publish(
      id,
      if water {
        water_page(row, all, lookup)
      } else {
        property_page(row)
      },
    )
    let key = if water {
      if row is { "paths": Array(_), .. } {
        @rt.text(row, "cat")
      } else {
        "lake"
      }
    } else {
      @rt.text(row, "district")
    }
    if !groups.contains(key) {
      groups[key] = []
    }
    let suffix = if water {
      ""
    } else {
      " — " + @rt.text(row, "submarket") + "; " + status(row)
    }
    groups[key].push(
      "- [" + @rt.text(row, "name") + "](./" + id + ".md)" + suffix,
    )
  }
  let sections = [
    for key, links in groups => {
      "## " +
      (if water { labels.get(key).unwrap_or(key) } else { key }) +
      "\n\n" +
      links.join("\n")
    }
  ].join("\n\n")
  let tick = "\u{60}"
  let header = if water {
    meta(
      domain, "Water entities", "Catalog of 39 water systems and 16 lakes in the preserved Beijing Sixth Ring dataset",
      "entity, water, index",
    ) +
    "# Water entities\n\nGenerated from dataset version " +
    tick +
    "1.0.0" +
    tick +
    ".\n\n"
  } else {
    meta(
      domain,
      "Property candidates",
      "Catalog of \{all.length()} review-gated Beijing new-home candidates from the 2026-08-08 submitted snapshots",
      "entity, real-estate, index",
    ) +
    "# Property candidates\n\nGenerated from dataset version " +
    tick +
    "1.4.0" +
    tick +
    ". These are candidates, not live\nrecommendations. Range matches do not prove that a qualifying unit remains.\n\n"
  }
  publish("index", header + sections + "\n")
  { "written_entity_pages": all.length(), "index": root + "/index.md" }
}
