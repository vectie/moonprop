///|
/// Evidence and interpretations have different lifetimes. A new reading
/// never promotes a planning number or changes a reviewed event by itself.
const CHRONICLE = "docs/project/industry-history.json"

///|
const CHRONICLE_VIEW = "public/history-data.js"

///|
#derive(FromJson)
priv struct Milestone {
  id : String
  topic : String
  layer : String
  period : String
  kind : String
  logged : String
  title : String
  note : String
  refs : Array[String]
  anchor : String
  replaces : String
  checks : String
}

///|
fn history_date(day : String) -> Bool {
  guard @rt.matches(day, "^[0-9]{4}-[0-9]{2}-[0-9]{2}$") else { return false }
  let ms = @rt.call(@rt.global("Date"), "parse", [@rt.js(day)])
  guard @rt.call(@rt.global("Number"), "isFinite", [ms]).to_string() == "true" else {
    return false
  }
  let date = @rt.global("Date").new([ms])
  @rt.call(date, "toISOString", []).to_string().has_prefix(day)
}

///|
fn history_source(s : Json) -> Json raise {
  let url = @rt.text(s, "url")
  let day = @rt.text(s, "date")
  let quote = @rt.text(s, "text")
  guard (day == "" || history_date(day)) &&
    @rt.matches(url, "^https?://[^/ ]+/") &&
    !quote.is_blank() &&
    !@rt.text(s, "issuer").is_blank() &&
    !@rt.text(s, "title").is_blank() else {
    fail("Invalid history citation " + url)
  }
  {
    "url": url,
    "date": day,
    "page": @rt.get(s, "page"),
    "issuer": @rt.text(s, "issuer"),
    "title": @rt.text(s, "title"),
    "text": quote,
    "digest": @rt.text(s, "digest"),
  }
}

///|
fn history_material(
  id : String,
  subject : String,
  city : String,
  row : Int32,
  label : String,
  seen : String,
  text : String,
  gap : String,
  docs : Array[Json],
) -> Json raise {
  guard !docs.is_empty() &&
    !subject.is_blank() &&
    !text.is_blank() &&
    history_date(seen) else {
    fail("Incomplete reading " + id)
  }
  let mut date = ""
  let mut undated = false
  let sources = []
  for item in docs {
    let s = history_source(item)
    let d = @rt.text(s, "date")
    if d == "" {
      undated = true
    }
    if d > date {
      date = d
    }
    sources.push(s)
  }
  guard date <= seen else {
    fail("Publication after reading " + id + " " + date + " " + seen)
  }
  {
    "id": id,
    "subject": subject,
    "city": city,
    "row": row,
    "label": label,
    "seen": seen,
    "date": if undated {
      ""
    } else {
      date
    },
    "text": text,
    "gap": gap,
    "sources": sources,
  }
}

///|
/// A fab position refers to a specific row in the frozen atlas, not a
/// company-wide identifier. Keep unassigned sites unmerged.
fn history_inputs(
  fabs : Json,
  research : Json,
  atlas : Json,
  more : Array[Json],
) -> Array[Json] raise {
  let out = []
  let names : Array[String] = []
  for city in @rt.array(atlas, "cities") {
    for entry in @rt.array(city, "entries") {
      names.push(@rt.text(entry, "name"))
    }
  }
  for w, wave in @rt.array(fabs, "waves") {
    for i, item in @rt.array(wave, "facts") {
      let source = @rt.get(item, "source")
      let site = @rt.text(item, "site")
      let row : Int32 = @json.from_json(@rt.get(item, "row"))
      guard row >= -1 && row < names.length() else { fail("Unknown factory") }
      let subject = if row < 0 || site == names[row] {
        site
      } else {
        names[row] + " · " + site
      }
      out.push(
        history_material(
          "f\{w+1}-\{i+1}",
          subject,
          @rt.text(item, "city"),
          row,
          @rt.text(item, "field") + " · " + @rt.text(item, "scope"),
          @rt.text(wave, "day"),
          @rt.text(source, "text"),
          "",
          [source],
        ),
      )
    }
  }
  for i, item in @rt.array(research, "notes") {
    let docs = @rt.array(item, "evidence")
    if docs.is_empty() {
      continue
    }
    let issuers : Array[String] = []
    for doc in docs {
      let issuer = @rt.text(doc, "issuer")
      if !issuers.contains(issuer) {
        issuers.push(issuer)
      }
    }
    out.push(
      history_material(
        "n\{i}",
        issuers.join("、"),
        "",
        -1,
        @rt.text(item, "layer") + " · " + @rt.text(item, "state"),
        @rt.text(research, "epoch"),
        @rt.text(item, "finding"),
        @rt.text(item, "gap"),
        docs,
      ),
    )
  }
  for item in more {
    let id = @rt.text(item, "id")
    guard @rt.matches(id, "^m-[a-z0-9-]+$") else {
      fail("Custom evidence id must start with m-")
    }
    out.push(
      history_material(
        id,
        @rt.text(item, "subject"),
        @rt.text(item, "city"),
        -1,
        @rt.text(item, "label"),
        @rt.text(item, "seen"),
        @rt.text(item, "text"),
        @rt.text(item, "gap"),
        @rt.array(item, "sources"),
      ),
    )
  }
  out
}

///|
fn history_key(m : Json) -> String {
  Json::array([
    @rt.get(m, "row"),
    @rt.get(m, "subject"),
    @rt.get(m, "text"),
    @rt.get(m, "sources"),
  ]).stringify()
}

///|
/// An upstream journal may refresh its epoch, drop a row or reuse its
/// position. Preserve the original observation and every cited revision.
fn history_archive(
  previous : Array[Json],
  fresh : Array[Json],
) -> Array[Json] raise {
  let all = []
  let ids = Set([])
  let keys = Set([])
  for m in previous {
    let id = @rt.text(m, "id")
    let row : Int32 = @json.from_json(@rt.get(m, "row"))
    let old = history_material(
      id,
      @rt.text(m, "subject"),
      @rt.text(m, "city"),
      row,
      @rt.text(m, "label"),
      @rt.text(m, "seen"),
      @rt.text(m, "text"),
      @rt.text(m, "gap"),
      @rt.array(m, "sources"),
    )
    let key = history_key(old)
    guard !ids.contains(id) &&
      !keys.contains(key) &&
      @rt.matches(id, "^[a-z0-9-]+$") else {
      fail("Duplicate or invalid archived reading " + id)
    }
    ids.insert(id)
    keys.insert(key)
    all.push(old)
  }
  for m in fresh {
    let key = history_key(m)
    let id = @rt.text(m, "id")
    if id.has_prefix("m-") && (ids.contains(id) || keys.contains(key)) {
      fail(
        "Material already archived. Reference its original id instead: " + id,
      )
    }
    if keys.contains(key) {
      continue
    }
    let next = if ids.contains(id) { id + "-" + @rt.digest(key) } else { id }
    guard !ids.contains(next) else { fail("Conflicting material id " + next) }
    all.push(if next == id { m } else { @rt.merge(m, { "id": next }) })
    keys.insert(key)
    ids.insert(next)
  }
  all
}

///|
/// Keep readiness, production and shipment distinct. Only test affirmative
/// headlines against the cited passage, never against our own research note.
fn history_stage_supported(title : String, quote : String) -> Bool {
  let shipping = "(交货|交付|发货|出货|供货)"
  let volume = "(大规模|批量|规模化|大批量)"
  let production = "(量产|投产|批量生产|大规模生产)"
  let delivery = @rt.matches(title, shipping)
  if (!delivery && !@rt.matches(title, production)) ||
    @rt.matches(
      title, "(尚未|未能|拟|预计|计划|有望|待验证)|准备$",
    ) {
    return true
  }
  if @rt.matches(
      quote, "(尚未|未能|计划|预计|准备|拟于|未实现|has not|not yet|expects? to|prepar|plans? to|targeted|scheduled|will )",
    ) {
    return false
  }
  if delivery {
    if @rt.matches(title, volume) {
      return @rt.matches(
        quote,
        volume +
        shipping +
        "|(mass|volume|large.scale) (deliveries|shipments|shipping)|shipped in volume",
      )
    }
    return @rt.matches(quote, shipping + "|shipped|delivered|shipments")
  }
  if @rt.matches(quote, "风险量产|试量产") {
    return @rt.matches(title, "风险量产|试量产")
  }
  @rt.matches(quote, production + "|投產|量產|(mass|volume)[ -]produc")
}

///|
fn history_project(inputs : Array[Json], entries : Array[Json]) -> Json raise {
  let lookup : Map[String, Json] = Map([])
  let mut last = ""
  for m in inputs {
    let id = @rt.text(m, "id")
    guard !lookup.contains(id) else { fail("Repeated material id " + id) }
    lookup[id] = m
    let seen = @rt.text(m, "seen")
    if seen > last {
      last = seen
    }
  }
  let events = []
  let index : Map[String, Json] = Map([])
  let replaced = Set([])
  for raw in entries {
    let e : Milestone = @json.from_json(raw)
    guard !index.contains(e.id) &&
      @rt.matches(e.id, "^[a-z0-9][a-z0-9-]+$") &&
      !e.title.is_blank() &&
      !e.topic.is_blank() &&
      !e.anchor.is_blank() &&
      !e.note.is_blank() &&
      !e.period.is_blank() &&
      !e.layer.is_blank() &&
      history_date(e.logged) &&
      e.kind is ("进展" | "计划" | "补证" | "更正" | "撤回") &&
      !e.refs.is_empty() else {
      fail("Invalid or repeated event " + e.id)
    }
    let refs = []
    let mut seen = ""
    let mut date = ""
    let mut undated = false
    for i, id in e.refs {
      guard lookup.get(id) is Some(m) else { fail("Missing source " + id) }
      if i == 0 {
        let quotes = @rt.array(m, "sources")
          .map(s => @rt.text(s, "text"))
          .filter(q => q.contains(e.anchor))
        guard !quotes.is_empty() else {
          fail("Source moved or citation changed " + id + " for " + e.id)
        }
        if e.kind is ("进展" | "更正") {
          guard history_stage_supported(e.title, e.anchor) &&
            quotes.any(q => history_stage_supported(e.title, q)) else {
            fail("Unsupported production or delivery stage " + e.id)
          }
        }
      }
      let d = @rt.text(m, "date")
      let read = @rt.text(m, "seen")
      if d == "" {
        undated = true
      }
      if d > date {
        date = d
      }
      if read > seen {
        seen = read
      }
      if !refs.contains(id) {
        refs.push(id)
      }
    }
    if undated {
      date = ""
    }
    guard e.logged >= seen else { fail("Entry predates evidence " + e.id) }
    if raw is { "year": year, .. } {
      guard year is String(y) &&
        @rt.matches(y, "^[0-9]{4}$") &&
        e.kind is ("进展" | "更正") &&
        e.period.contains(y) &&
        y <= (if date == "" { seen } else { date }) else {
        fail("Unsupported event year " + e.id)
      }
    }
    if e.logged > last {
      last = e.logged
    }
    if e.checks != "" {
      guard index.get(e.checks) is Some(plan) &&
        !replaced.contains(e.checks) &&
        @rt.text(plan, "kind") == "计划" &&
        @rt.text(plan, "topic") == e.topic &&
        e.kind == "进展" &&
        @rt.text(plan, "logged") <= e.logged &&
        (date == "" || @rt.text(plan, "date") <= date) else {
        fail("Invalid plan link " + e.id)
      }
    }
    if e.kind is ("更正" | "撤回") ||
      (e.kind == "计划" && e.replaces != "") {
      guard index.get(e.replaces) is Some(old) &&
        (e.kind != "计划" || @rt.text(old, "kind") == "计划") &&
        !replaced.contains(e.replaces) &&
        @rt.text(old, "topic") == e.topic &&
        e.logged >= @rt.text(old, "logged") &&
        (date == "" || date >= @rt.text(old, "date")) else {
        fail("Invalid revision " + e.id)
      }
      replaced.insert(e.replaces)
    } else if e.replaces != "" {
      fail("Only a revised plan, correction or withdrawal replaces a record")
    }
    let row = @rt.merge(raw, { "seen": seen, "date": date, "refs": refs })
    index[e.id] = row
    events.push(row)
  }
  { "events": events, "items": inputs, "last": last }
}

///|
fn history_write(path : String, content : String) -> Unit raise {
  if @rt.exists(path) && @rt.read(path) == content {
    return
  }
  @rt.write(path + ".part", content)
  ignore(
    @rt.checked(@rt.builtin("fs"), "renameSync", [
      @rt.js(path + ".part"),
      @rt.js(path),
    ]),
  )
}

///|
/// Read only the committed ledger. Unpublished upstream work must not leak
/// into the answer. A late filing can produce a new reading without a new event.
fn history_changes(report : Json, start : String, end : String) -> Json raise {
  guard history_date(start) && history_date(end) && start <= end else {
    fail("Expected an inclusive date range YYYY-MM-DD YYYY-MM-DD")
  }
  let items = []
  let backfilled = []
  let undated = []
  let events = []
  let previous : Map[String, Array[String]] = Map([])
  let revised = Set([])
  let topics = Set([])
  for m in @rt.array(report, "items") {
    let seen = @rt.text(m, "seen")
    if seen < start || seen > end {
      continue
    }
    let date = @rt.text(m, "date")
    let id = @rt.text(m, "id")
    if date == "" {
      undated.push(id)
    } else if date < start {
      backfilled.push(id)
    }
    items.push(m)
  }
  for e in @rt.array(report, "events") {
    let day = @rt.text(e, "logged")
    if day > end {
      continue
    }
    if day < start {
      revised.insert(@rt.text(e, "replaces"))
    } else {
      topics.insert(@rt.text(e, "topic"))
      events.push(e)
    }
  }
  for e in @rt.array(report, "events") {
    let id = @rt.text(e, "id")
    let topic = @rt.text(e, "topic")
    if @rt.text(e, "logged") < start &&
      topics.contains(topic) &&
      !revised.contains(id) {
      let ids = previous.get(topic).unwrap_or([])
      ids.push(id)
      previous[topic] = ids
    }
  }
  {
    "from": start,
    "to": end,
    "counts": {
      "materials": items.length(),
      "backfilled": backfilled.length(),
      "undated": undated.length(),
      "events": events.length(),
    },
    "previous": previous,
    "events": events,
    "backfilled": backfilled,
    "undated": undated,
    "materials": items,
  }
}

///|
/// Exclude even the ids, names and summaries written by a later researcher.
/// Date each source independently so an old quote survives a later annotation.
fn history_public(materials : Array[Json], day : String) -> Json raise {
  guard history_date(day) else { fail("Expected cutoff YYYY-MM-DD") }
  let quotes : Array[Json] = []
  let seen = Set([])
  for material in materials {
    for s in @rt.array(material, "sources") {
      let d = @rt.text(s, "date")
      if !history_date(d) || d > day {
        continue
      }
      let source = history_source(s)
      let row : Json = {
        "date": d,
        "url": @rt.text(source, "url"),
        "page": @rt.get(source, "page"),
        "text": @rt.text(source, "text"),
      }
      let key = row.stringify()
      if !seen.contains(key) {
        quotes.push(row)
        seen.insert(key)
      }
    }
  }
  { "through": day, "sources": quotes }
}

///|
fn chronology(args : Array[String]) -> Json raise {
  let base = @rt.load(CHRONICLE)
  guard base is { "materials": Array(materials), "events": Array(entries), .. } else {
    fail("Invalid industry history")
  }
  if args is ["as-of", day] {
    return history_public(materials, day)
  }
  if args is ["changes", start, end] {
    return history_changes(history_project(materials, entries), start, end)
  }
  let additions = []
  match args {
    ["append", file] => {
      let batch = @rt.load(file)
      guard batch is { "materials": Array(more), "events": Array(events), .. } &&
        !(more.is_empty() && events.is_empty()) else {
        fail("Expected a nonempty batch")
      }
      additions.append(more)
      entries.append(events)
    }
    ["validate"] | ["sync-app"] => ()
    _ =>
      fail(
        "chronicle sync-app | validate | append FILE | changes FROM TO | as-of DAY",
      )
  }
  let inputs = history_inputs(
    @rt.load(STUDY + "fab-research.json"),
    @rt.load(STUDY + "research.json"),
    @rt.load("raw/domains/industry/cn-wafer-fabs/v1/data.json"),
    additions,
  )
  let archive = history_archive(materials, inputs)
  let report = history_project(archive, entries)
  let added = archive.length() - materials.length()
  let output = "window.MOONPROP_HISTORY=" +
    report.stringify().replace_all(old="<", new="\\u003c") +
    ";\n"
  if args is ["validate"] {
    guard added == 0 && @rt.read(CHRONICLE_VIEW) == output else {
      fail("Run chronicle sync-app")
    }
  } else {
    if added > 0 || args is ["append", _] {
      let rows = archive.map(m => m.stringify()).join(",\n    ")
      history_write(
        CHRONICLE,
        "{\n  \"materials\": [\n    " +
        rows +
        "\n  ],\n  \"events\": " +
        Json::array(entries)
        .stringify(indent=2)
        .replace_all(old="\n", new="\n  ") +
        "\n}\n",
      )
    }
    history_write(CHRONICLE_VIEW, output)
  }
  {
    "last": @rt.get(report, "last"),
    "events": entries.length(),
    "readings": archive.length(),
    "added": added,
    "input": inputs.length(),
  }
}
