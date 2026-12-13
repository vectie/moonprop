///|
let policy_cache : Ref[(String, String)?] = Ref(None)

///|
fn keeper_policy() -> (String, String) raise {
  if policy_cache.val is Some(cached) {
    return cached
  }
  let text = @rt.read("skills/moonbook-keeper-query/SKILL.md")
  let pair = (text, @rt.digest(text) + ":" + TOOL_VERSION)
  policy_cache.val = Some(pair)
  pair
}

///|
fn now() -> Double {
  @rt.call(@rt.global("performance"), "now", []).cast()
}

///|
fn intent(query : Json) -> String {
  @rt.text(query, "domain") + "." + @rt.text(query, "operation")
}

///|
async fn record_query(
  key : String,
  query : Json,
  status : String,
  start : Double,
  ok : Bool,
) -> Unit noraise {
  let agent = if status == "hit" { "moonclaw-cache" } else { "moonclaw" }
  let elapsed = (now() - start).round().max(0)
  let values = [
    Json(key),
    Json(intent(query)),
    Json(query.stringify()),
    Json(status),
    Json(agent),
    Json(elapsed),
    Json(ok),
    if ok {
      @json.null
    } else {
      Json("Error")
    },
  ]
  ignore(rows(pool(), sql_log, values~)) catch {
    _ =>
      @rt.invoke(@rt.global("console"), "warn", [
        @rt.js("MoonBook query telemetry was not recorded."),
      ])
  }
}

///|
let keeper_slots : @async.Semaphore = Semaphore(
  bounded_env("MOONPROP_KEEPER_POOL_SIZE", 1, 16, 3),
)

///|
let in_flight : Map[String, @js.Promise[String]] = Map([])

///|
async fn fresh_answer(
  key : String,
  fingerprint : String,
  policy : String,
  language : String,
  query : Json,
  question : String,
  skill : String,
) -> String {
  keeper_slots.acquire()
  defer keeper_slots.release()
  let packet = query_keeper(query)
  let reply = sanitize(
    completion(
      "structured-" + key[:32].to_owned(),
      structured_prompt(question, packet, skill),
    ),
  )
  let ttl = bounded_env("MOONPROP_KEEPER_CACHE_TTL_SECONDS", 60, 604800, 86400)
  ignore(
    rows(pool(), sql_cache, values=[
      Json(key),
      Json(fingerprint),
      Json(policy),
      Json(intent(query)),
      Json(query.stringify()),
      Json(packet.stringify()),
      Json(reply),
      Json(language),
      Json(ttl),
    ]),
  )
  reply
}

///|
async fn structured_answer(question : String, query : Json) -> String {
  let started = now()
  let fingerprint = field_or(
    first(pool(), sql_fingerprint),
    "fingerprint",
    "empty",
  )
  let (skill, policy) = keeper_policy()
  let language = query_language(question)
  let key = cache_key(fingerprint, query, language, policy)
  if first(pool(), sql_hit, values=[Json(key)])
    is { "answer": String(reply), .. } {
    record_query(key, query, "hit", started, true)
    return sanitize(reply)
  }
  if in_flight.get(key) is Some(shared) {
    let answer = shared.wait()
    record_query(key, query, "coalesced", started, true)
    return answer
  }
  let work = @js.Promise::from_async(() => {
    fresh_answer(key, fingerprint, policy, language, query, question, skill)
  })
  in_flight[key] = work
  defer in_flight.remove(key)
  errdefer @async.protect_from_cancel(() => {
    record_query(key, query, "miss", started, false)
  })
  let answer = work.wait()
  record_query(key, query, "miss", started, true)
  answer
}

///|
async fn answer(body : Json) -> String {
  let message = @rt.text(body, "message").trim().to_owned()
  guard !message.is_empty() else { fail("message is required") }
  guard message.length() <= 2000 else { fail("message is too long") }
  if boundary_refusal(message) is Some(reason) {
    return reason
  }
  let context = @rt.text(body, "context")
  let id = @rt.text(body, "session_id")
  let session = if valid_session(id) { id } else { "browser" }
  match choose_tool(message, context, session) {
    Some(query) => {
      guard database_ready() else {
        fail("The MoonBook catalog is temporarily unavailable.")
      }
      structured_answer(message, query)
    }
    None => {
      let (skill, _) = keeper_policy()
      sanitize(
        completion(
          session,
          freeform_prompt(message, context, map_snapshot(context), skill),
        ),
      )
    }
  }
}
