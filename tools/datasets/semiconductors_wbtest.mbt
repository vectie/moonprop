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
