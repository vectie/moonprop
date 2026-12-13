///|
test "joint developers split on supported punctuation and whitespace" {
  assert_eq(
    developer_parts("北京建工地产×北京城建地产×住总金第"),
    ["北京建工地产", "北京城建地产", "住总金第"],
  )
  assert_eq(developer_parts("a x b ＆ c、d/e+ f"), [
    "a", "b", "c", "d", "e", "f",
  ])
}

///|
test "cache ignores JSON object key order, includes dataset fingerprint and policy" {
  let a : Json = { "b": 2, "a": 1 }
  let b : Json = { "a": 1, "b": 2 }
  assert_eq(stable_json(a), stable_json(b))
  let key = cache_key("v1", a, "zh-CN", "policy")
  assert_eq(key, cache_key("v1", b, "zh-CN", "policy"))
  assert_not_eq(key, cache_key("v2", a, "zh-CN", "policy"))
  assert_not_eq(key, cache_key("v1", a, "zh-CN", "new"))
}
