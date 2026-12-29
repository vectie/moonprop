///|
fn reading(
  id : String,
  day : String,
  seen : String,
  text : String,
) -> Json raise {
  let source : Json = {
    "issuer": "甲",
    "url": "https://example.org/" + day,
    "title": "进展报告",
    "date": day,
    "page": 1,
    "text": text,
    "digest": "x",
  }
  history_material(
    id,
    "甲厂",
    "甲市",
    0,
    "进度 · 在建",
    seen,
    text,
    "",
    [source],
  )
}

///|
fn history_test_event(id : String, material_id : String, kind : String) -> Json {
  {
    "id": id,
    "topic": "甲厂",
    "period": "2025 年",
    "layer": "工厂",
    "kind": kind,
    "title": "产线进度",
    "note": "待核实产能",
    "anchor": "产线",
    "refs": [material_id],
    "checks": "",
    "replaces": "",
    "logged": "2026-01-02",
  }
}

///|
test "the first reading survives a refreshed epoch, deletion and source position reuse" {
  let m = reading("f1-2", "2025-01-01", "2025-01-02", "产线")
  let later = @rt.merge(m, { "id": "f2-8", "seen": "2026-01-01" })
  let revision = reading("f1-2", "2025-01-01", "2026-01-01", "产线修订版")
  let next = history_archive([m], [later, revision])
  assert_eq(next.length(), 2)
  assert_eq(next[0], m)
  assert_true(@rt.text(next[1], "id") != "f1-2")
  assert_eq(history_archive(next, []), next)
  assert_eq(history_archive(next, [revision, later]), next)
}

///|
test "a repeated quote in a new filing is retained, dates are independent and unknown days stay unknown" {
  assert_true(history_date("2024-02-29"))
  assert_false(history_date("2025-02-29"))
  assert_false(history_date("2026-13-12"))
  let a = reading("f1-1", "2024-01-01", "2025-01-02", "产线")
  let b = reading("f1-2", "2025-01-02", "2025-01-03", "产线")
  let c = reading("f1-3", "", "2025-01-04", "产线")
  let inputs = history_archive([], [a, b, c])
  assert_eq(inputs.length(), 3)
  let target = history_test_event("target", "f1-1", "计划")
  let run = @rt.merge(history_test_event("run", "f1-2", "进展"), {
    "checks": "target",
  })
  let correction = @rt.merge(history_test_event("edit", "f1-2", "更正"), {
    "replaces": "run",
  })
  let note = @rt.merge(history_test_event("unknown", "f1-3", "补证"), {
    "refs": ["f1-3", "f1-2"],
  })
  let result = history_project(inputs, [target, run, correction, note])
  let events = @rt.array(result, "events")
  assert_eq(events.length(), 4)
  assert_true(
    events[0]
    is {
      "date": "2024-01-01",
      "seen": "2025-01-02",
      "logged": "2026-01-02",
      ..
    },
  )
  assert_true(events[1] is { "date": "2025-01-02", "checks": "target", .. })
  assert_true(events[2] is { "replaces": "run", .. })
  assert_true(events[3] is { "date": "", "seen": "2025-01-04", .. })
}

///|
test "reject ungrounded entries and ambiguous corrections before publishing" {
  let m = reading("f1-2", "2025-01-01", "2026-01-01", "产线")
  let original = history_test_event("first", "f1-2", "进展")
  let correction = @rt.merge(history_test_event("edit", "f1-2", "撤回"), {
    "replaces": "first",
  })
  for
    batch in [
      [original, original],
      [correction],
      [original, correction, @rt.merge(correction, { "id": "second" })],
      [original, @rt.merge(correction, { "topic": "乙厂" })],
      [original, @rt.merge(correction, { "logged": "2026-01-01" })],
      [original, @rt.merge(correction, { "kind": "计划" })],
      [@rt.merge(original, { "anchor": "产量" })],
      [@rt.merge(original, { "year": "2026" })],
      [@rt.merge(original, { "year": "2025", "kind": "计划" })],
      [@rt.merge(original, { "logged": "2025-01-01" })],
      [@rt.merge(original, { "refs": ["unknown"] })],
      [@rt.merge(original, { "checks": "unknown" })],
    ] {
    try history_project([m], batch) catch {
      _ => continue
    } noraise {
      _ => fail("Accepted invalid batch")
    }
  }
}

///|
test "the published projection can be rebuilt without a live upstream or network" {
  let report = chronology(["validate"])
  assert_true(report is { "added": 0, .. })
  let ledger = @rt.load(CHRONICLE)
  let result = history_project(
    history_archive(@rt.array(ledger, "materials"), []),
    @rt.array(ledger, "events"),
  )
  assert_eq(@rt.get(result, "last"), @rt.get(report, "last"))
  assert_true(
    @rt.array(result, "events").any(e => {
      e is { "checks": "sh-target", "kind": "进展", .. }
    }),
  )
}

///|
test "changes use first ingestion and entry dates, with a point-in-time baseline" {
  let a = reading("f1-1", "2024-01-01", "2025-12-29", "产线")
  let b = reading("f1-2", "2025-12-01", "2026-01-02", "产线投产")
  let c = reading("f1-3", "", "2026-01-02", "产线")
  let d = reading("f1-4", "2026-01-02", "2026-01-03", "产线")
  let plan = @rt.merge(history_test_event("first", "f1-1", "计划"), {
    "logged": "2025-12-30",
  })
  let check = @rt.merge(history_test_event("second", "f1-2", "进展"), {
    "checks": "first",
  })
  let future = @rt.merge(history_test_event("third", "f1-4", "撤回"), {
    "logged": "2026-01-03",
    "replaces": "second",
  })
  let report = history_project([a, b, c, d], [plan, check, future])
  let delta = history_changes(report, "2026-01-02", "2026-01-02")
  assert_true(
    delta
    is {
      "previous": { "甲厂": ["first"], .. },
      "events": [{ "id": "second", .. }],
      "backfilled": ["f1-2"],
      "undated": ["f1-3"],
      "counts": { "materials": 2, "events": 1, .. },
      ..
    },
  )
  assert_true(
    history_changes(report, "2026-01-04", "2026-01-04")
    is { "events": [], "materials": [], .. },
  )
}

///|
test "a schedule supersedes just the named plan and cannot be checked through an obsolete version" {
  let a = reading("f1-1", "2024-01-01", "2025-01-02", "产线")
  let b = reading("f1-2", "2025-01-02", "2025-01-03", "产线")
  let one = history_test_event("plan-a", "f1-1", "计划")
  let other = history_test_event("plan-b", "f1-1", "计划")
  let update = @rt.merge(history_test_event("delay", "f1-2", "计划"), {
    "replaces": "plan-a",
  })
  let done = @rt.merge(history_test_event("done", "f1-2", "进展"), {
    "checks": "delay",
    "logged": "2026-01-03",
  })
  let report = history_project([a, b], [one, other, update, done])
  let change = history_changes(report, "2026-01-03", "2026-01-03")
  assert_true(
    change is { "previous": { "甲厂": ["plan-b", "delay"], .. }, .. },
  )
  try
    history_project([a, b], [
      one,
      update,
      @rt.merge(done, { "checks": "plan-a" }),
    ])
  catch {
    _ => ()
  } noraise {
    _ => fail("Accepted obsolete plan")
  }
}

///|
test "a stage must be supported by the original passage" {
  assert_false(
    history_stage_supported("已大规模交货", "has completed development"),
  )
  assert_false(history_stage_supported("已发货", "计划发货"))
  assert_false(history_stage_supported("已量产", "风险量产阶段"))
  assert_false(history_stage_supported("批量出货", "已出货样品"))
  assert_true(history_stage_supported("批量交付", "began volume shipments"))
  let m = reading("f1-1", "2024-01-01", "2025-01-02", "产线尚未量产")
  let claim = @rt.merge(history_test_event("story", "f1-1", "进展"), {
    "title": "已量产",
    "anchor": "量产",
  })
  try history_project([m], [claim]) catch {
    _ => ()
  } noraise {
    _ => fail("Accepted a clipped quote")
  }
}

///|
test "a public packet exposes only dated originals, no retrospective metadata or counts" {
  let a = reading("f1-1", "2020-01-01", "2026-01-01", "甲")
  let b = reading("f1-2", "2020-01-02", "2026-01-01", "后续答案")
  let c = reading("f1-3", "", "2026-01-01", "缺日")
  let mixed = @rt.merge(a, {
    "text": "后续答案",
    "sources": @rt.array(a, "sources") + @rt.array(b, "sources"),
  })
  let first = history_public([mixed, a, b, c], "2020-01-01")
  assert_eq(first, history_public([a], "2020-01-01"))
  assert_true(first is { "sources": [{ "text": "甲", .. }], .. })
  assert_false(first.stringify().contains("2026"))
  assert_false(first.stringify().contains("甲厂"))
}

///|
test "an editorial note cannot serve as an original quote" {
  let note = @rt.merge(
    reading("f1-1", "2024-01-01", "2026-01-01", "工厂公告"),
    { "text": "产线" },
  )
  try
    history_project([note], [history_test_event("event", "f1-1", "进展")])
  catch {
    _ => ()
  } noraise {
    _ => fail("Accepted a note as a citation")
  }
}
