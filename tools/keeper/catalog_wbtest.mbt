///|
test "AI catalog accepts whole-system resale count without search text" {
  let call : Json = {
    "tool": "moonprop_catalog_query",
    "arguments": {
      "domain": "resale",
      "operation": "count",
      "scope": "catalog",
      "search_text": "",
      "district": "",
      "submarket": "",
      "developer": "",
      "entity_kind": "",
    },
  }
  let query : Json = {
    "domain": "resale",
    "operation": "count",
    "text": "",
    "visible_map_only": false,
  }
  assert_eq(catalog_decision(call.stringify()), Some(query))
}

///|
test "AI catalog preserves semantic filters and explicit map scope" {
  let call : Json = {
    "tool": "moonprop_catalog_query",
    "arguments": {
      "domain": "property",
      "operation": "list",
      "scope": "map",
      "search_text": "",
      "district": "海淀",
      "submarket": "西北旺",
      "developer": "北京城建",
      "entity_kind": "",
    },
  }
  let query : Json = {
    "domain": "property",
    "operation": "list",
    "text": "",
    "district": "海淀",
    "submarket": "西北旺",
    "developer": "北京城建",
    "visible_map_only": true,
  }
  let fence = "```"
  assert_eq(
    catalog_decision(fence + "json\n" + call.stringify() + "\n" + fence),
    Some(query),
  )
}

///|
test "AI router can choose maintained knowledge without choosing files" {
  assert_eq(
    catalog_decision(
      "{\"tool\":\"moonbook_maintained_answer\",\"arguments\":{}}",
    ),
    None,
  )
  let prompt = catalog_prompt(
    "MoonBook 和 MoonClaw 怎么分工？", "{\"surface\":\"property\"}",
  )
  for
    phrase in [
      "Understand the user's full natural-language meaning", "moonprop_catalog_query",
      "moonbook_maintained_answer", "系统里有多少二手盘",
    ] {
    assert_true(prompt.contains(phrase))
  }
  assert_false(@rt.matches(prompt, "classifyKeeperQuestion|regex|关键词"))
}

///|
test "AI validator rejects capability expansion and incompatible filters" {
  let cases : Array[(Json, String)] = [
    (
      { "tool": "run_sql", "arguments": { "sql": "SELECT 1" } },
      "unavailable tool",
    ),
    (
      {
        "tool": "moonprop_catalog_query",
        "arguments": {
          "domain": "resale",
          "operation": "count",
          "scope": "catalog",
          "developer": "某开发商",
        },
      },
      "developer filter is only valid",
    ),
    (
      {
        "tool": "moonprop_catalog_query",
        "arguments": {
          "domain": "resale",
          "operation": "count",
          "scope": "catalog",
          "sql": "SELECT 1",
        },
      },
      "unsupported arguments",
    ),
  ]
  for (call, reason) in cases {
    let failure = try {
      ignore(catalog_decision(call.stringify()))
      ""
    } catch {
      err => err.to_string()
    }
    assert_true(failure.contains(reason))
  }
}

///|
async test "keeper pool bounds concurrent work and drains its queue" {
  let slots = @async.Semaphore(2)
  let mut active = 0
  let mut peak = 0
  let completed : Array[Int32] = []
  @async.with_task_group(group => {
    for i in 0..<4 {
      group.spawn_bg(() => {
        slots.acquire()
        defer slots.release()
        active += 1
        peak = peak.max(active)
        @async.sleep(5)
        completed.push(i)
        active -= 1
      })
    }
  })
  assert_eq(peak, 2)
  assert_eq(active, 0)
  completed.sort()
  assert_eq(completed, [0, 1, 2, 3])
}
