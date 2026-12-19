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
        is ("产品目录"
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
        origins.insert(Json([kind, code, u, hash]).stringify())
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
            Json([@rt.text(source, "kind"), code, u, digest]).stringify(),
          )
        ) else {
        fail("Missing source or page")
      }
      issuers.insert(code)
      files.insert(digest)
    }
    if state is ("互证" | "互补" | "冲突") &&
      (issuers.length() < 2 || files.length() < 2) {
      fail("Repeated source")
    }
  }
  guard high == last else { fail("Incomplete research wave") }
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
  {
    "valid": true,
    "waves": @rt.get(journal, "completed"),
    "notes": @rt.array(journal, "notes").length(),
    "edges": @rt.array(atlas, "edges").length(),
  }
}
