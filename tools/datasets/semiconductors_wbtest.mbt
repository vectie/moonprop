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
