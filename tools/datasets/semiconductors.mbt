///|
const CHIPS = "raw/domains/industry/cn-semiconductors/v1/"

///|
const CHIP_APP = "public/semiconductors/"

///|
const STUDY = "docs/project/cn-semiconductors/"

///|
/// Project the journal separately. A second PDF from the same reporter, or
/// the same PDF on two portals, cannot give independent corroboration.
fn validate_research(atlas : Json, research : Json) -> Unit raise {
  guard atlas
    is {
      "nodes": Object(nodes),
      "edges": Array(edges),
      "stats": { "date": String(day), .. },
      ..
    } &&
    research
    is {
      "baseline": String(base),
      "completed": Number(last, ..),
      "notes": Array(notes),
      ..
    } &&
    base == day else {
    fail("Mismatched atlas and journal")
  }
  let anchors = Set([])
  for e in edges {
    guard e is { "from": String(a), "to": String(b), "url": String(u), .. } &&
      nodes.contains(a) &&
      nodes.contains(b) &&
      (u.has_prefix("https://") || u.has_prefix("http://")) else {
      fail("Invalid supply edge")
    }
    anchors.insert(a + ">" + b)
  }
  let trails : Map[String, Double] = Map([])
  for t in @rt.array(research, "trails") {
    guard t
      is {
        "a": String(a),
        "b": String(b),
        "name": String(name),
        "wave": Number(w, ..),
        "layer": String(layer),
        "url": String(url),
        "page": page,
        ..
      } &&
      nodes.contains(a) &&
      !name.is_blank() &&
      (
        (
          nodes.get(b) is Some({ "name": String(original), .. }) &&
          original == name
        ) ||
        @rt.matches(b, "^lead-[0-9]+-[0-9]+$")
      ) &&
      notes.any(n => {
        n
        is {
          "wave": Number(i, ..),
          "layer": String(l),
          "lead": String(label),
          ..
        } &&
        i == w &&
        l == layer &&
        label == name &&
        @rt.array(n, "evidence").any(e => {
          @rt.text(e, "url") == url &&
          @rt.get(e, "page") == page &&
          @rt.text(e, "code") == a &&
          @rt.text(e, "text").contains(name)
        })
      }) else {
      fail("Missing source for research lead")
    }
    trails[a + ">" + b] = w
  }
  let origins = Set([])
  let mut high = 0.0
  for note in notes {
    guard note
      is {
        "wave": Number(w, ..),
        "a": String(a),
        "b": String(b),
        "layer": "产品"
        | "协作"
        | "工厂"
        | "技术演化",
        "plan": { "question": String(_), .. },
        "state": String(state),
        "finding": String(finding),
        "gap": String(_),
        "checks": Array(_),
        "evidence": Array(refs),
        ..
      } &&
      (
        anchors.contains(a + ">" + b) ||
        (trails.get(a + ">" + b) is Some(prior) && prior < w)
      ) &&
      w >= 1.0 &&
      w >= high &&
      w <= last &&
      w.floor() == w &&
      finding.is_empty() == refs.is_empty() else {
      fail("Invalid research anchor or missing pages")
    }
    high = w
    validate_chip_evidence(note, refs, state, origins)
  }
  guard high == last else { fail("Incomplete research wave") }
  validate_product(@rt.get(research, "product"))
}

///|
fn validate_chip_evidence(
  note : Json,
  refs : Array[Json],
  state : String,
  origins : Set[String],
) -> Unit raise {
  // Only receipts produced before or during this question can back it.
  for check in @rt.array(note, "checks") {
    guard check
      is {
        "details": {
          "documents": Array(docs),
          "request": { "kind": String(kind), .. },
          ..
        },
        "hits": Array(hits),
        ..
      } else {
      continue
    }
    guard kind
      is ("项目查证"
      | "站内查证"
      | "自编采集"
      | "页眉识别"
      | "原件追读"
      | "跨站查证"
      | "产品目录"
      | "环评"
      | "招投标"
      | "客户认证"
      | "论文"
      | "专利") else {
      fail("Unknown material")
    }
    for d in docs {
      guard d
        is {
          "url": String(u),
          "digest": String(hash),
          "code": String(code),
          ..
        } &&
        hits.contains(Json(u)) &&
        @rt.matches(u, "^https://[A-Za-z0-9.-]+/[^\\s<>]*$") &&
        !hash.is_empty() else {
        fail("Missing MoonFind receipt")
      }
      let direct = kind is ("项目查证" | "站内查证") &&
        check is { "details": { "strategy": "literal", .. }, .. } &&
        !(check is { "details": { "collector": _, .. }, .. })
      if kind is ("项目查证" | "站内查证") &&
        !direct &&
        !(check
        is { "details": { "collector": { "language": "MoonBit", .. }, .. }, .. }) {
        fail("Missing MoonBit selector")
      }
      if kind == "项目查证" &&
        !(check
        is { "details": { "inspection": { "inputs": Number(_), .. }, .. }, .. }) {
        fail("Missing material inspection")
      }
      if !direct &&
        kind is ("项目查证" | "站内查证" | "自编采集") &&
        !(check
        is {
          "details": {
            "collector": {
              "verified": true,
              "revision": String(id),
              "passed": Number(n, ..),
              "program": { "code": Array(lines), "tests": Array(cases), .. },
              ..
            },
            ..
          },
          ..
        } &&
        @rt.matches(id, "^[a-f0-9]{64}$") &&
        n >= 2 &&
        n == cases.length().to_double() &&
        !lines.is_empty()) {
        fail("Untested collector cannot support evidence")
      }
      if kind
        is ("项目查证"
        | "站内查证"
        | "自编采集"
        | "跨站查证"
        | "原件追读"
        | "页眉识别") {
        let attempts = @rt.array(@rt.get(check, "details"), "trials")
        guard attempts.any(row => {
          row is { "url": String(link), "status": "原文", .. } && link == u
        }) else {
          fail("A search result or denied page cannot support a claim")
        }
      }
      if kind == "项目查证" {
        let attempts = @rt.array(@rt.get(check, "details"), "trials")
        for attempt in attempts {
          if attempt
            is { "url": String(link), "status": "原文", "page": page, .. } &&
            link == u {
            origins.insert(Json((kind, code, u, hash, page)).stringify())
          }
        }
      } else {
        origins.insert(Json([kind, code, u, hash]).stringify())
      }
    }
  }
  let issuers = Set([])
  let files = Set([])
  for source in refs {
    guard source
      is {
        "code": String(code),
        "issuer": String(_),
        "digest": String(digest),
        "url": String(u),
        "page": Number(p, ..),
        "text": String(s),
        ..
      } &&
      p >= 1.0 &&
      p.floor() == p &&
      !s.is_blank() &&
      !digest.is_empty() &&
      (
        u.has_prefix("https://static.cninfo.com.cn/finalpage/") ||
        u.has_prefix("https://pdf.dfcfw.com/pdf/") ||
        origins.contains(
          if source is { "kind": "项目查证", .. } {
            Json(("项目查证", code, u, digest, p)).stringify()
          } else {
            Json([@rt.text(source, "kind"), code, u, digest]).stringify()
          },
        )
      ) else {
      fail("Missing source or page")
    }
    if source is { "kind": "项目查证", .. } &&
      !origins.contains(Json(("项目查证", code, u, digest, p)).stringify()) {
      fail("Project citation must refer to a read page")
    }
    issuers.insert(code)
    files.insert(digest)
  }
  if state is ("互证" | "互补" | "冲突") &&
    (issuers.length() < 2 || files.length() < 2) {
    fail("Repeated source")
  }
}

///|
fn inventory_link(j : Json) -> Unit raise {
  guard j is { "url": String(u), "digest": String(d), .. } &&
    @rt.matches(u, "^https://[A-Za-z0-9.-]+/[^\\s<>]*$") &&
    @rt.matches(d, "^[a-f0-9]{64}$") else {
    fail("Missing original in inventory")
  }
}

///|
fn validate_inventory(report : Json, model : String) -> Unit raise {
  guard report
    is {
      "profile": { "model": String(part), .. },
      "usage": { "audit": Object(_), .. },
      "table": {
        "source": original,
        "rows": Array(rows),
        "count": Number(count, ..),
        "balanced": balanced,
        "remaining": Number(missed, ..),
        "totalPage": Number(page, ..),
        ..
      },
      "status": status,
      ..
    } &&
    part == model else {
    fail("Mismatched product inventory")
  }
  inventory_link(original)
  let mut units = 0.0
  for row in rows {
    guard row
      is {
        "page": Number(p, ..),
        "count": Number(n, ..),
        "raw": String(line),
        ..
      } &&
      p > 0 &&
      n > 0 &&
      !line.is_blank() else {
      fail("Missing inventory line")
    }
    units += n
  }
  if units != count ||
    (balanced is true && (page < 1 || missed != 0 || rows.is_empty())) {
    fail("Inconsistent equipment count")
  }
  for e in @rt.array(report, "editions") {
    inventory_link(e)
  }
  let extra = if report is { "reread": { "review": review, .. }, .. } {
    [review]
  } else {
    []
  }
  for view in [status] + extra {
    for f in @rt.array(view, "findings") {
      guard f is { "sources": Array(sources), .. } && !sources.is_empty() else {
        fail("Missing inventory evidence")
      }
      for s in sources {
        inventory_link(s)
      }
    }
  }
}

///|
fn validate_study(report : Json, model : String) -> Unit raise {
  guard report
    is {
      "model": String(part),
      "observed": { "observations": Array(records), .. },
      "routes": { "trials": Array(trials), .. },
      "learned": { "history": Array(_), .. },
      "audit": { "keep": Array(_), .. },
      ..
    } &&
    part == model else {
    fail("Mismatched reading")
  }
  for r in records {
    guard r
      is { "source": source, "field": String(key), "value": String(value), .. } &&
      !key.is_blank() &&
      !value.is_blank() &&
      !@rt.text(source, "text").is_blank() else {
      fail("Uncited reading")
    }
    inventory_link(source)
  }
  for t in trials {
    if t is { "status": "读取正文", .. } {
      inventory_link(t)
    }
  }
  fn verify_refs(refs : Array[Json], kind : String) -> Unit raise {
    for entry in refs {
      guard entry is Number(n, ..) &&
        n >= 0 &&
        n < records.length().to_double() &&
        n.to_int().to_double() == n &&
        @rt.text(records[n.to_int()], "kind") == kind else {
        fail("Misclassified equipment reference")
      }
    }
  }
  if report is { "comparison": comp, .. } && !(comp is Null) {
    guard comp
      is {
        "items": Array(items),
        "other": Array(other),
        "budgetSource": source,
        ..
      } else {
      fail("Missing equipment comparison")
    }
    inventory_link(source)
    verify_refs(other, "设备计划")
    for i, item in items {
      guard item
        is {
          "index": Number(n, ..),
          "design": Array(design),
          "actual": Array(actual),
          ..
        } &&
        i.to_double() == n else {
        fail("Missing comparison row")
      }
      verify_refs(design, "设备计划")
      verify_refs(actual, "设备实装")
    }
  }
}

///|
fn validate_product(product : Json) -> Unit raise {
  if product is Null {
    return
  }
  guard product
    is {
      "selection": { "model": String(model), "evidence": Array(initial), .. },
      "steps": Array(steps),
      "rounds": Number(last, ..),
      ..
    } &&
    @rt.matches(model, "^[A-Za-z0-9._-]{3,32}$") &&
    initial.length() > 0 &&
    initial.iter().all(s => @rt.text(s, "text").contains(model)) else {
    fail("Missing cited part number")
  }
  if product is { "inventory": report, .. } && !(report is Null) {
    validate_inventory(report, model)
  }
  if product is { "study": report, .. } && !(report is Null) {
    validate_study(report, model)
  }
  let origins = Set([])
  validate_chip_evidence(
    @rt.get(product, "selection"),
    initial,
    "单方",
    origins,
  )
  let mut high = 0.0
  let quotes = Set([ for s in initial => s.stringify() ])
  let pages = Set([ for s in initial => @rt.text(s, "url") ])
  for step in steps {
    guard step
      is {
        "round": Number(n, ..),
        "scope": String(scope),
        "plan": {
          "stage": "材料"
          | "设备"
          | "工厂"
          | "工艺"
          | "验证"
          | "下游应用",
          ..
        },
        "state": String(state),
        "evidence": Array(refs),
        "finding": String(finding),
        ..
      } &&
      n >= 1.0 &&
      n.floor() == n &&
      n >= high &&
      n <= high + 1.0 &&
      refs.is_empty() == finding.is_empty() &&
      (scope == "待查") == refs.is_empty() else {
      fail("Invalid product step")
    }
    for check in @rt.array(step, "checks") {
      for hit in @rt.array(check, "hits") {
        if hit is String(u) {
          pages.insert(u)
        }
      }
    }
    validate_chip_evidence(step, refs, state, origins)
    let exact = Set([])
    for s in refs {
      if scope != "旁证" {
        quotes.insert(s.stringify())
      }
      guard pages.contains(@rt.text(s, "url")) else {
        fail("Unretrieved product reference")
      }
      if @rt.matches(
          @rt.text(s, "text"),
          "(^|[^A-Za-z0-9_-])" +
          model.replace_all(old=".", new="\\.") +
          "([^A-Za-z0-9_-]|[0-9]{2,5}\\*|$)",
        ) {
        exact.insert(@rt.text(s, "code"))
      }
    }
    if scope == "型号" &&
      (exact.is_empty() || (state == "互证" && exact.length() < 2)) {
      fail("Another model or only one direct disclosure")
    }
    high = n
  }
  guard high == last else { fail("Incomplete product research") }
  for link in @rt.array(product, "links") {
    guard link
      is {
        "from": String(a),
        "to": String(b),
        "state": String(result),
        "evidence": Array(refs),
        "scope": String(scope),
        ..
      } &&
      a != b &&
      refs.length() > 0 &&
      refs.iter().all(s => quotes.contains(s.stringify())) else {
      fail("Uncited product relation")
    }
    validate_chip_evidence(link, refs, result, origins)
    let supporting = refs.filter(s => {
      let names = @rt.text(s, "issuer") +
        " " +
        @rt.text(s, "title") +
        " " +
        @rt.text(s, "text")
      names.contains(a) &&
      names.contains(b) &&
      (
        scope != "型号" ||
        @rt.matches(
          @rt.text(s, "text"),
          "(^|[^A-Za-z0-9_-])" +
          model.replace_all(old=".", new="\\.") +
          "([^A-Za-z0-9_-]|[0-9]{2,5}\\*|$)",
        )
      )
    })
    if supporting.is_empty() ||
      (
        result == "互证" &&
        Set([ for s in supporting => @rt.text(s, "code") ]).length() < 2
      ) {
      fail("Unbound cooperation")
    }
  }
}

///|
fn chip_action(args : Array[String]) -> Json raise {
  let raw = @rt.read(CHIPS + "data.json")
  let atlas = @json.parse(raw)
  let manifest = @rt.load(CHIPS + "manifest.json")
  guard @rt.digest(raw) == @rt.text(manifest, "sha256") &&
    @rt.text(manifest, "canonical_path") == CHIPS + "data.json" else {
    fail("Unexpected national semiconductor data")
  }
  let path = STUDY + "research.json"
  let journal = match args {
    ["project", file] | ["preview", file, _] => @rt.load(file)
    ["sync-app"] | ["validate"] => @rt.load(path)
    _ =>
      fail(
        "semiconductors validate | sync-app | project JOURNAL | preview JOURNAL APP_DIR",
      )
  }
  validate_research(atlas, journal)
  let data = "window.CHIP_ATLAS=" + raw.trim().to_owned() + ";\n"
  let reviewed = @rt.load(STUDY + "reviewed.json")
  guard reviewed is Array(rows) && atlas is { "nodes": Object(nodes), .. } else {
    fail("Missing reviewed paths")
  }
  for row in rows {
    guard nodes.contains(@rt.text(row, "from")) &&
      nodes.contains(@rt.text(row, "to")) &&
      @rt.text(row, "url").has_prefix("https://static.cninfo.com.cn/finalpage/") else {
      fail("Unknown subject or document")
    }
  }
  let catalogue = @rt.load(STUDY + "origins.json")
  let excluded = @rt.load(STUDY + "excluded.json")
  guard catalogue is Array(entries) && excluded is Array(skipped) else {
    fail("Missing source list")
  }
  for entry in entries {
    guard entry
      is {
        "issuer": String(id),
        "url": String(link),
        "digest": String(hash),
        ..
      } &&
      nodes.contains(id) &&
      !skipped.contains(Json(link)) &&
      link.has_prefix("https://") &&
      hash.length() == 64 else {
      fail("Invalid source list")
    }
  }
  let published = @rt.merge(journal, {
    "reviewed": reviewed,
    "origins": catalogue,
    "excluded": excluded,
  })
  let notes = "window.CHIP_RESEARCH=" +
    published.stringify().replace_all(old="<", new="\\u003c") +
    ";\n"
  if args is ["project", _] {
    @rt.save(path, journal)
  }
  let root = if args is ["preview", _, dir] { dir + "/" } else { CHIP_APP }
  if !(args is ["validate"]) {
    if args is ["sync-app"] || !@rt.exists(root + "atlas.js") {
      @rt.write(root + "atlas.js", data)
    }
    let out = root + "research.js"
    @rt.write(out + ".part", notes)
    ignore(
      @rt.checked(@rt.builtin("fs"), "renameSync", [
        @rt.js(out + ".part"),
        @rt.js(out),
      ]),
    )
  }
  guard @rt.read(root + "atlas.js") == data &&
    @rt.read(root + "research.js") == notes else {
    fail("Outdated chip projection")
  }
  if args is (["sync-app"] | ["project", _]) {
    ignore(chronology(["sync-app"]))
  }
  {
    "valid": true,
    "waves": @rt.get(journal, "completed"),
    "notes": @rt.array(journal, "notes").length(),
    "edges": @rt.array(atlas, "edges").length(),
  }
}
