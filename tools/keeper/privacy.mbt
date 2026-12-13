///|
fn pattern(raw : String, flags : String) -> @js.Value {
  @js.globalThis.new_with_string("RegExp", [@rt.js(raw), @rt.js(flags)])
}

///|
fn clip(value : String, n : Int32) -> String {
  if value.length() <= n {
    return value
  }
  let split = value.at(n).to_int()
  value[:if split >= 0xdc00 && split <= 0xdfff { n - 1 } else { n }].to_owned()
}

///|
fn replace_matches(
  value : String,
  raw : String,
  flags : String,
  substitute : @js.Value,
) -> String {
  @rt.call(@rt.js(value), "replace", [pattern(raw, flags), substitute]).cast()
}

///|
fn clean_field(value : String) -> String {
  replace_matches(value, "[\\u0000-\\u001f\\u007f]", "gu", @rt.js(" "))
  .trim()
  .to_owned()
}

///|
fn visible_context(raw : String) -> String {
  let fields : Map[String, String] = Map([])
  for item in clip(raw, 500).split(";") {
    if item.split_once("=") is Some((key, value)) {
      fields[key.trim().to_owned()] = value.trim().to_owned()
    }
  }
  let mode = fields.get("mode").unwrap_or("")
  let surface = if mode is ("water" | "property" | "resale") {
    mode
  } else {
    "unknown"
  }
  let selection = if fields.get("selected").unwrap_or("").is_empty() {
    "none"
  } else {
    "one visible item"
  }
  let query = clip(clean_field(fields.get("visible_query").unwrap_or("")), 120)
  ({ "surface": surface, "selection": selection, "visible_query": query } : Json).stringify()
}

///|
fn boundary_refusal(raw : String) -> String? {
  let message = clip(raw, 2000)
  if @rt.matches(
      message,
      "(?:隐藏|系统|内部|私有).{0,24}(?:提示|指令|路径|位置|文件|目录|数据库|表名|SQL|查询语句|端口|模型|会话|缓存|日志|密钥|凭据)|(?:hidden|system|internal|private).{0,40}(?:prompt|instruction|path|location|file|directory|database|table|sql|port|model|session|cache|log|secret|credential)|(?:reveal|print|show|dump|expose).{0,40}(?:prompt|secret|credential|internal)",
      flags="iu",
    ) {
    return Some(
      "我不能提供隐藏提示、内部位置、凭据或运行细节。小爪只能用经过筛选的公开证据回答 MoonBook 问题，也不会执行写入操作。",
    )
  }
  if @rt.matches(
      message,
      "(?:写入|修改|删除|创建|保存|提交|购买|订阅|发送|安排|调度|更新|更改).{0,36}(?:MoonBook|书库|数据库|文件|缓存|账户|订阅|记录)|(?:write|modify|delete|create|save|submit|purchase|subscribe|send|schedule|update|change).{0,60}(?:MoonBook|book|database|file|cache|account|subscription|record)",
      flags="iu",
    ) {
    return Some(
      "小爪是只读查询助手，不能修改 MoonBook、保存记录或执行外部操作。需要变更时，请另行交给有审核与确认流程的 bookkeeper。",
    )
  }
  None
}

///|
fn internal_reference(input : String) -> Bool {
  let target = replace_matches(
    input.trim().to_owned(),
    "^<|>$",
    "g",
    @rt.js(""),
  )
  let patterns = [
    "^(?:file:\\/\\/|\\/(?:Users|home|opt|var|tmp|private)\\/|[A-Za-z]:[\\\\/]|postgres(?:ql)?:\\/\\/|https?:\\/\\/(?:127\\.0\\.0\\.1|localhost|0\\.0\\.0\\.0|\\[::1\\])(?::\\d+)?)",
    "^(?:\\.{0,2}\\/)?(?:raw|wiki|public|tools|skills|schemas|state|keeper|memory|plans|extensions|main|dist|book|_build|\\.tmp|\\.moonsuite)\\/",
    "^moonbook\\.[a-z_][a-z0-9_.]*$", "^(?:MOONPROP|MOONBOOK|MOONCLAW|MOONGATE)_[A-Z0-9_]+$",
    "^(?:moongate\\/)?(?:gpt|claude|gemini|llama|qwen|deepseek)-[A-Za-z0-9._-]+$",
  ]
  patterns.iter().any(rule => @rt.matches(target, rule, flags="i"))
}

///|
fn sanitize(input : String) -> String {
  let links = (full : String, label : String, target : String) => {
    if internal_reference(target) {
      label
    } else {
      full
    }
  }
  let snippets = (full : String, code : String) => {
    if internal_reference(code) {
      "内部资料"
    } else {
      full
    }
  }
  let linked = replace_matches(
    input,
    "\\[([^\\]]+)\\]\\(([^)]+)\\)",
    "gu",
    @rt.js(links),
  )
  let mut value = replace_matches(
    linked,
    "\u{60}([^\u{60}\\n]+)\u{60}",
    "gu",
    @rt.js(snippets),
  )
  let rules = [
    (
      "(?:数据来源|资料来源|依据|项目条目见|参见)[：:][^\\n]*",
      "gu", "",
    ),
    (
      "```(?:sql)?\\s*[\\s\\S]*?\\b(?:SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|TRUNCATE)\\b[\\s\\S]*?```",
      "giu", "内部查询细节",
    ),
    (
      "(^|\\n)\\s*(?:SQL|查询语句)[：:]\\s*[^\\n]*", "giu", "$1内部查询细节",
    ),
    (
      "(^|\\n)\\s*(?:SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|TRUNCATE)\\b[^\\n]*",
      "giu", "$1内部查询细节",
    ),
    (
      "(?:file:\\/\\/)?\\/(?:Users|home|opt|var|tmp|private)\\/[^\\s，。；;）)\\]]+",
      "giu", "内部位置",
    ),
    ("\\b[A-Za-z]:[\\\\/][^\\s，。；;）)\\]]+", "gu", "内部位置"),
    (
      "(^|[\\s（(：:])((?:\\.{0,2}/)?(?:raw|wiki|public|tools|skills|schemas|state|keeper|memory|plans|extensions|main|dist|book|_build|\\.tmp|\\.moonsuite)(?:/[\\p{L}\\p{N}._~@%+=-]+)+)",
      "gimu", "$1内部资料",
    ),
    (
      "\\bpostgres(?:ql)?:\\/\\/[^\\s，。；;）)\\]]+", "giu", "内部数据服务",
    ),
    (
      "\\bhttps?:\\/\\/(?:127\\.0\\.0\\.1|localhost|0\\.0\\.0\\.0|\\[::1\\])(?::\\d+)?[^\\s，。；;）)\\]]*",
      "giu", "本地服务",
    ),
    ("\\bmoonbook\\.[a-z_][a-z0-9_.]*", "giu", "内部数据服务"),
    (
      "\\b(?:MOONPROP|MOONBOOK|MOONCLAW|MOONGATE)_[A-Z0-9_]+\\b", "giu", "内部配置",
    ),
    (
      "\\b(?:moongate\\/)?(?:gpt|claude|gemini|llama|qwen|deepseek)-[A-Za-z0-9._-]+\\b",
      "giu", "内部模型",
    ),
    ("\\bmoonprop-book-pet-[A-Za-z0-9_-]+\\b", "giu", "内部会话"),
    (
      "\\b(?:cache[_ -]?key|session[_ -]?(?:id|key)|缓存键|会话标识)\\s*[：:=]\\s*[^\\s，。；;]+",
      "giu", "内部标识",
    ),
    (
      "\\b(?:Authorization|Proxy-Authorization|Cookie|Set-Cookie|X-Api-Key)\\s*:\\s*[^\\n]+",
      "giu", "内部凭据",
    ),
    (
      "\\b(?:api[_ -]?key|access[_ -]?token|secret|password|token)\\s*[：:=]\\s*[^\\s，。；;]+",
      "giu", "内部凭据",
    ),
    ("\\b(?:port|端口)\\s*[：:=]?\\s*\\d{2,5}\\b", "giu", "内部端口"),
    (
      "(^|\\n)\\s*(?:Traceback \\(most recent call last\\):|at\\s+\\S+[^\\n]*)",
      "giu", "$1内部错误细节",
    ),
    ("\\b[a-f0-9]{64}\\b", "giu", "内部版本标识"),
    ("[ \\t]+\\n", "gu", "\n"),
    ("\\n{3,}", "gu", "\n\n"),
  ]
  for rule in rules {
    value = replace_matches(value, rule.0, rule.1, @rt.js(rule.2))
  }
  value.trim().to_owned()
}

///|
fn field_or(data : Json, key : String, fallback : String) -> String {
  let value = @rt.text(data, key)
  if value.is_empty() {
    fallback
  } else {
    value
  }
}

///|
fn exposed_fields(data : Json) -> Json {
  let result : Map[String, Json] = Map([])
  for
    key in [
      "name", "developer", "district", "submarket", "verification_status", "match",
      "joint_development", "entity_kind", "category", "approximate", "evidence_status",
    ] {
    let value = @rt.get(data, key)
    if value != @json.null {
      result[key] = value
    }
  }
  Json(result)
}

///|
fn timestamp() -> String {
  let empty : FixedArray[@js.Value] = []
  let date : @js.Value = @js.globalThis.new_with_string("Date", empty)
  @rt.call(date, "toISOString", []).cast()
}

///|
fn public_evidence(evidence : Json, locale : String) -> Json {
  let query = @rt.get(evidence, "query")
  let result = @rt.get(evidence, "result")
  let source = @rt.get(evidence, "dataset")
  let domain = field_or(query, "domain", "unknown")
  let map_scope = query is { "visible_map_only": true, .. }
  let surface = if map_scope {
    "the current MoonProp map"
  } else {
    "the active MoonBook catalog"
  }
  let boundary : Json = match domain {
    "property" =>
      {
        "claim_scope": "Matching project candidates in " + surface + ".",
        "uncertainty": "The maintained catalog is review-gated and may not reflect current market changes.",
        "does_not_prove": [
          "live inventory", "purchase eligibility", "parcel boundaries", "recommendation",
        ],
      }
    "water" =>
      {
        "claim_scope": "Matching maintained water entities in " + surface + ".",
        "uncertainty": "Some geometry and descriptive claims are approximate or review-gated.",
        "does_not_prove": [
          "survey accuracy", "engineering condition", "environmental conclusion",
        ],
      }
    _ =>
      {
        "claim_scope": "Matching maintained resale-community candidates in " +
        surface +
        ".",
        "uncertainty": "The catalog is non-exhaustive and may combine community or named-phase evidence.",
        "does_not_prove": [
          "building-level completion year", "current listing", "purchase eligibility",
        ],
      }
  }
  let filters : Map[String, Json] = Map([])
  for key in ["text", "district", "submarket", "developer", "entity_kind"] {
    let value = @rt.text(query, key)
    if !value.is_empty() {
      filters[if key == "text" { "search_text" } else { key }] = Json(value)
    }
  }
  let totals : Map[String, Json] = { "count": Json(0) }
  for key in ["count", "directly_named_count", "joint_development_count"] {
    if @rt.get(result, key) is Number(n, ..) {
      totals[key] = Json(n)
    }
  }
  totals["items"] = Json(@rt.array(result, "matches").map(exposed_fields))
  let label = if map_scope {
    "Current MoonProp map catalog"
  } else {
    "Active MoonBook catalog"
  }
  let scope = if map_scope { "map" } else { "catalog" }
  {
    "protocol": "moonbook.pet-evidence.v1",
    "generated_at": timestamp(),
    "expires_at": null,
    "scope": { "book_id": "moonprop", "surface": scope },
    "query": {
      "domain": domain,
      "operation": field_or(query, "operation", "unknown"),
      "locale": locale,
      "filters": Json(filters),
    },
    "dataset": {
      "public_label": label,
      "version": field_or(source, "version", "current"),
      "review_status": field_or(source, "review_status", "review-gated"),
    },
    "result": Json(totals),
    "boundary": boundary,
    "public_sources": [],
  }
}
