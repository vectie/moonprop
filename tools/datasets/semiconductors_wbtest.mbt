///|
test "national journal preserves source boundaries" {
  assert_true(chip_action(["validate"]) is { "valid": true, .. })
  let atlas : Json = {
    "nodes": { "a": {}, "b": {} },
    "edges": [{ "from": "a", "to": "b", "url": "https://example.org/" }],
    "stats": { "date": "d" },
  }
  let source : Json = {
    "url": "https://static.cninfo.com.cn/finalpage/f.PDF",
    "code": "a",
    "issuer": "A",
    "page": 1,
    "digest": "hash",
    "text": "甲",
  }
  let n : Json = {
    "a": "a",
    "b": "b",
    "wave": 1,
    "layer": "工厂",
    "checks": [],
    "state": "单方",
    "plan": { "question": "哪一家" },
    "gap": "地址",
    "finding": "甲",
    "evidence": [source],
  }
  validate_research(atlas, { "baseline": "d", "completed": 1, "notes": [n] })
  for
    bad in [
      @rt.merge(n, { "b": "c" }),
      @rt.merge(n, { "evidence": [] }),
      @rt.merge(n, { "state": "互证", "evidence": [source, source] }),
      @rt.merge(n, {
        "evidence": [@rt.merge(source, { "url": "javascript:void(0)" })],
      }),
    ] {
    try
      validate_research(atlas, {
        "baseline": "d",
        "completed": 1,
        "notes": [bad],
      })
    catch {
      _ => continue
    } noraise {
      _ => fail("Unbound evidence in journal")
    }
  }
}

///|
test "external evidence must be on a previously read page, including a corporate home page" {
  let atlas : Json = {
    "nodes": { "a": {}, "b": {} },
    "stats": { "date": "d" },
    "edges": [{ "from": "a", "to": "b", "url": "https://example.org/" }],
  }
  let link = "https://example.org/"
  let doc : Json = {
    "code": "a",
    "issuer": "甲",
    "url": link,
    "page": 1,
    "text": "工艺",
    "digest": "d1",
    "kind": "产品目录",
  }
  let check : Json = {
    "hits": [link],
    "details": { "request": { "kind": "产品目录" }, "documents": [doc] },
  }
  let n : Json = {
    "wave": 1,
    "a": "a",
    "b": "b",
    "layer": "产品",
    "state": "单方",
    "finding": "工艺",
    "gap": "应用",
    "plan": { "question": "型号" },
    "checks": [check],
    "evidence": [doc],
  }
  validate_research(atlas, { "baseline": "d", "completed": 1, "notes": [n] })
  for
    bad in [
      @rt.merge(n, { "checks": [] }),
      @rt.merge(n, { "evidence": [@rt.merge(doc, { "digest": "d2" })] }),
    ] {
    try
      validate_research(atlas, {
        "baseline": "d",
        "completed": 1,
        "notes": [bad],
      })
    catch {
      _ => continue
    } noraise {
      _ => fail("Unbound source")
    }
  }
}

///|
test "product projection preserves page ownership, exact parts and the difference between context and an edge" {
  let url = "https://static.cninfo.com.cn/finalpage/2024-04-26/1.PDF"
  let source : Json = {
    "code": "688001",
    "issuer": "某甲",
    "page": 1,
    "title": "招股书",
    "url": url,
    "digest": "a",
    "text": "芯片AX300使用COG",
  }
  let sel : Json = { "model": "AX300", "evidence": [source] }
  let link : Json = {
    "scope": "型号",
    "stage": "工艺",
    "state": "单方",
    "from": "AX300",
    "to": "COG",
    "evidence": [source],
  }
  let product : Json = {
    "selection": sel,
    "links": [link],
    "steps": [],
    "rounds": 0,
  }
  validate_product(product)
  let suffix = @rt.merge(source, { "text": "AX300C使用COG" })
  let step : Json = {
    "round": 1,
    "scope": "型号",
    "plan": { "stage": "工艺" },
    "state": "单方",
    "evidence": [suffix],
    "finding": "型号混用",
  }
  for
    bad in [
      @rt.merge(product, { "links": [@rt.merge(link, { "to": "别家" })] }),
      @rt.merge(product, { "links": [@rt.merge(link, { "state": "互证" })] }),
      @rt.merge(product, { "rounds": 1, "steps": [step] }),
      @rt.merge(product, {
        "links": [@rt.merge(link, { "evidence": [suffix] })],
      }),
    ] {
    try validate_product(bad) catch {
      _ => continue
    } noraise {
      _ => fail("Unbound model or customer")
    }
  }
}

///|
test "only a successful cross-site read can promote an indexed address" {
  let url = "https://example.com/driver.pdf"
  let receipt : Json = {
    "url": url,
    "digest": "abc",
    "code": "web-example.com",
  }
  let page = @rt.merge(receipt, {
    "kind": "跨站查证",
    "text": "MX03 chip AX301",
    "page": 3,
    "issuer": "example.com",
  })
  let make = fn(result : String) -> Json {
    {
      "checks": [
        {
          "details": {
            "request": { "kind": "跨站查证" },
            "trials": [{ "url": url, "status": result }],
            "documents": [receipt],
          },
          "hits": [url],
        },
      ],
    }
  }
  validate_chip_evidence(make("原文"), [page], "单方", Set([]))
  try
    validate_chip_evidence(make("HTTP 403"), [page], "单方", Set([]))
  catch {
    _ => return
  } noraise {
    _ => fail("Cited a blocked page")
  }
}

///|
test "a collector citation must have a tested version and an actual read" {
  let url = "https://sample.example/line"
  let doc : Json = { "url": url, "code": "web-sample.example", "digest": "abc" }
  let evidence = @rt.merge(doc, {
    "kind": "自编采集",
    "issuer": "sample.example",
    "text": "line 3",
    "page": 1,
  })
  let report : Json = {
    "revision": "a".repeat(64),
    "passed": 2,
    "verified": true,
    "program": { "code": ["example"], "tests": [{}, {}] },
  }
  let mut kind = "自编采集"
  let trial = fn(r : Json, status : String) -> Json {
    {
      "checks": [
        {
          "details": {
            "collector": r,
            "request": { "kind": kind },
            "documents": [doc],
            "trials": [{ "url": url, "status": status }],
          },
          "hits": [url],
        },
      ],
    }
  }
  validate_chip_evidence(trial(report, "原文"), [evidence], "单方", Set([]))
  for
    packet in [
      trial(report, "HTTP 403"),
      trial(@rt.merge(report, { "passed": 0 }), "原文"),
      trial(@rt.merge(report, { "verified": false }), "原文"),
    ] {
    try validate_chip_evidence(packet, [evidence], "单方", Set([])) catch {
      _ => continue
    } noraise {
      _ => fail("Unverified collector")
    }
  }
  kind = "站内查证"
  let from_site = @rt.merge(evidence, { "kind": kind })
  let compiled = @rt.merge(report, { "language": "MoonBit" })
  validate_chip_evidence(
    trial(compiled, "原文"),
    [from_site],
    "单方",
    Set([]),
  )
  try
    validate_chip_evidence(
      trial(report, "原文"),
      [from_site],
      "单方",
      Set([]),
    )
  catch {
    _ => ()
  } noraise {
    _ => fail("A legacy program was reported as MoonBit")
  }
  let direct : Json = {
    "checks": [
      {
        "details": {
          "request": { "kind": kind },
          "strategy": "literal",
          "documents": [doc],
          "trials": [{ "url": url, "status": "原文" }],
        },
        "hits": [url],
      },
    ],
  }
  validate_chip_evidence(direct, [from_site], "单方", Set([]))
}

///|
test "project inspections cannot substitute an OCR lead or a neighboring page" {
  let doc : Json = {
    "url": "https://static.cninfo.com.cn/finalpage/report.PDF",
    "digest": "hash",
    "code": "123456",
  }
  let cite = @rt.merge(doc, {
    "page": 3,
    "text": "原表",
    "issuer": "公司",
    "kind": "项目查证",
  })
  let packet : Json = {
    "checks": [
      {
        "hits": ["https://static.cninfo.com.cn/finalpage/report.PDF"],
        "details": {
          "request": { "kind": "项目查证" },
          "documents": [doc],
          "strategy": "literal",
          "inspection": { "inputs": 3 },
          "trials": [
            @rt.merge(doc, { "page": 3, "status": "原文" }),
            @rt.merge(doc, { "page": 4, "status": "OCR 待核" }),
          ],
        },
      },
    ],
  }
  validate_chip_evidence(packet, [cite], "单方", Set([]))
  try
    validate_chip_evidence(
      packet,
      [@rt.merge(cite, { "page": 4 })],
      "单方",
      Set([]),
    )
  catch {
    _ => ()
  } noraise {
    _ => fail("OCR admitted")
  }
}

///|
test "equipment report is scoped to one product and retains the sum and source" {
  let source : Json = {
    "digest": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
    "url": "https://example.org/file.pdf",
  }
  let table : Json = {
    "source": source,
    "count": 3,
    "rows": [{ "count": 3, "page": 2, "raw": "冲压机 3" }],
    "remaining": 0,
    "totalPage": 3,
    "balanced": true,
  }
  let report : Json = {
    "profile": { "model": "XY21" },
    "usage": { "audit": {} },
    "editions": [],
    "table": table,
    "status": { "findings": [] },
  }
  validate_inventory(report, "XY21")
  for
    bad in [
      @rt.merge(report, { "profile": { "model": "XX22" } }),
      @rt.merge(report, { "table": @rt.merge(table, { "count": 4 }) }),
      @rt.merge(report, {
        "editions": [@rt.merge(source, { "url": "javascript:alert(1)" })],
      }),
    ] {
    try validate_inventory(bad, "XY21") catch {
      _ => continue
    } noraise {
      _ => fail("Accepted unrelated data")
    }
  }
}

///|
test "planned equipment cannot appear in the installed column or come from a search hit" {
  let source : Json = {
    "url": "https://example.org/project.pdf",
    "text": "预计购入 12 台",
    "digest": "a".repeat(64),
  }
  let plan : Json = {
    "source": source,
    "kind": "设备计划",
    "field": "预计购入",
    "value": "12",
  }
  let report : Json = {
    "model": "XYZ",
    "audit": { "keep": [] },
    "routes": { "trials": [] },
    "learned": { "history": [] },
    "observed": { "observations": [plan] },
    "comparison": {
      "items": [{ "index": 0, "design": [0], "actual": [] }],
      "other": [],
      "budgetSource": source,
    },
  }
  validate_study(report, "XYZ")
  for
    bad in [
      @rt.merge(report, { "model": "OTHER" }),
      @rt.merge(report, {
        "routes": {
          "trials": [{ "status": "读取正文", "title": "摘要" }],
        },
      }),
      @rt.merge(report, {
        "comparison": {
          "items": [{ "index": 0, "design": [], "actual": [0] }],
          "other": [],
          "budgetSource": source,
        },
      }),
      @rt.merge(report, {
        "observed": {
          "observations": [
            @rt.merge(plan, {
              "source": @rt.merge(source, { "url": "javascript:alert(0)" }),
            }),
          ],
        },
      }),
    ] {
    try validate_study(bad, "XYZ") catch {
      _ => continue
    } noraise {
      _ => fail("Invalid reading passed")
    }
  }
}
