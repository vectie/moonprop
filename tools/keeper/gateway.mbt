///|
fn safe_gateway(input : String) -> Bool {
  let url : @js.Value = @js.Error_::wrap(() => {
    @js.globalThis.new_with_string("URL", [@rt.js(input.trim().to_owned())])
  }) catch {
    _ => return false
  }
  fn field(key : String) -> String {
    @rt.prop(url, key).to_string()
  }
  field("protocol") == "http:" &&
  field("hostname") is ("127.0.0.1" | "localhost") &&
  !field("port").is_empty() &&
  field("port") != "0" &&
  field("pathname") == "/" &&
  ["username", "password", "search", "hash"]
  .iter()
  .all(k => field(k).is_empty())
}

///|
fn gateway(moongate : Bool) -> String {
  let (name, base) = if moongate {
    ("MOONPROP_MOONGATE_URL", "http://127.0.0.1:15721")
  } else {
    ("MOONPROP_MOONCLAW_GATEWAY_URL", "http://127.0.0.1:18123")
  }
  let value = env(name, fallback=base).trim().to_owned()
  if safe_gateway(value) {
    value.trim_end(chars="/").to_owned()
  } else {
    base
  }
}

///|
fn valid_session(value : String) -> Bool {
  @rt.matches(value, "^[A-Za-z0-9_-]{1,80}$")
}

///|
fn safe_model(value : String) -> Bool {
  @rt.matches(value, "^[A-Za-z0-9][A-Za-z0-9._:/-]{0,119}$")
}

///|
fn model_name() -> String {
  let value = env("MOONPROP_MOONGATE_MODEL").trim().to_owned()
  if safe_model(value) {
    value
  } else {
    "deepseek-v4-flash"
  }
}

///|
fn catalog_has_model(value : Json, expected : String) -> Bool {
  let items = match value {
    { "models": Array(rows), .. } => rows
    _ => @rt.array(value, "data")
  }
  items
  .iter()
  .any(row => {
    field_or(row, "id", field_or(row, "slug", @rt.text(row, "name"))) ==
    expected
  })
}

///|
fn transport_error(timeout : Bool, duration : Int32) -> String {
  if timeout {
    "The keeper took longer than \{(duration+500)/1000} seconds. It may still be working; please ask again."
  } else {
    "The local keeper service is unavailable. Restart the pet service and ask again."
  }
}

///|
async fn fetch_local(url : String, config : Json, timeout : Int32) -> @js.Value {
  let options = @rt.options(config)
  let signal = @rt.call(@rt.global("AbortSignal"), "timeout", [@rt.js(timeout)])
  options.set_with_string("signal", signal)
  await_call(@js.globalThis, "fetch", [@rt.js(url), options]) catch {
    _ => fail(transport_error(signal.get_with_string("aborted"), timeout))
  }
}

///|
async fn probe(
  base : String,
  expected : String,
  timeout : Int32,
) -> Bool noraise {
  if !safe_gateway(base) {
    return false
  }
  try {
    let path = if expected.is_empty() {
      "/health"
    } else {
      "/openclaw/v1/models"
    }
    let response = fetch_local(base + path, {}, timeout)
    guard response.get_with_string("ok") else { return false }
    expected.is_empty() ||
    catalog_has_model(@rt.json(await_call(response, "json", [])), expected)
  } catch {
    _ => false
  }
}

///|
async fn readiness() -> (Bool, Bool) {
  @async.with_task_group(group => {
    let gate = group.spawn(() => probe(gateway(true), "", 1500))
    let catalog = group.spawn(() => probe(gateway(true), model_name(), 1500))
    let claw = group.spawn(() => probe(gateway(false), "", 1500))
    let db = group.spawn(() => database_ready())
    (gate.wait() && catalog.wait() && claw.wait(), db.wait())
  })
}

///|
fn extract_reply(data : Json) -> String raise {
  guard data is { "session": { "messages": Array(messages), .. }, .. } else {
    fail("The keeper returned an unreadable response.")
  }
  for i in 0..<messages.length() {
    let item = messages[messages.length() - i - 1]
    if item is { "role": "assistant", "kind": "assistant", .. } {
      let value = @rt.text(item, "content").trim().to_owned()
      if !value.is_empty() {
        return if value.length() > 6000 {
          clip(value, 6000) + "…"
        } else {
          value
        }
      }
    }
  }
  fail("The keeper completed without a text reply.")
}

///|
async fn completion(key : String, prompt : String) -> String {
  let cwd = @rt.call(@rt.global("process"), "cwd", []).to_string()
  let packet : Json = {
    "content": prompt,
    "cwd": cwd,
    "model": "moongate/" + model_name(),
  }
  let headers : Map[String, Json] = {
    "Content-Type": Json("application/json; charset=utf-8"),
    "Accept": Json("application/json"),
  }
  let token = env("MOONPROP_MOONCLAW_GATEWAY_TOKEN")
  if !token.is_empty() {
    headers["Authorization"] = Json("Bearer " + token)
  }
  let config : Json = {
    "method": "POST",
    "headers": Json(headers),
    "body": packet.stringify(),
  }
  let timeout = bounded_env(
    "MOONPROP_MOONCLAW_QUERY_TIMEOUT_MS", 10000, 300000, 150000,
  )
  let url = gateway(false) +
    "/v1/cowork/sessions/moonprop-book-pet-" +
    key +
    "/messages"
  let response = fetch_local(url, config, timeout)
  let text = await_call(response, "text", []).to_string()
  let parsed = @json.parse(text) catch {
    _ => fail("The keeper returned an unreadable response.")
  }
  guard response.get_with_string("ok") else {
    let error = @rt.get(parsed, "error")
    let detail = if error == @json.null {
      @rt.prop(response, "statusText").to_string()
    } else {
      field_or(error, "message", @rt.value_text(error))
    }
    fail("The keeper could not complete the request: " + detail)
  }
  extract_reply(parsed)
}

///|
async fn choose_tool(
  question : String,
  context : String,
  session : String,
) -> Json? {
  let key = "router-" + session
  let first = completion(key, catalog_prompt(question, context))
  catalog_decision(first) catch {
    err => {
      let next = completion(
        key, "Your previous response was not a valid available tool call.\nReturn exactly one JSON tool-call object matching the schema from the preceding routing request. Do not add prose or new fields.",
      )
      catalog_decision(next) catch {
        _ =>
          fail(
            "The keeper could not select a safe read-only interface: " +
            @rt.error(err),
          )
      }
    }
  }
}
