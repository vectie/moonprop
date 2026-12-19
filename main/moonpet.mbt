///| MoonClaw-powered, read-only MoonBook query companion.

///|
struct MoonpetMessage {
  from_user : Bool
  text : String
}

///|
fn browser_moonpet_session_id() -> String {
  let key = "moonprop.moonpet.session.v1"
  @js.Error_::wrap(
    () => {
      let storage = global("localStorage")
      if defined(storage) {
        let existing = call(storage, "getItem", [web(key)])
        if existing.is_string() {
          let s : String = existing.cast()
          if s.length() > 0 &&
            s.length() <= 80 &&
            s
            .iter()
            .all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | '-')) {
            return existing
          }
        }
      }
      let crypto = global("crypto")
      let random = if defined(crypto) && defined(prop(crypto, "randomUUID")) {
        call(crypto, "randomUUID", []).to_string().replace_all(old="-", new="")
      } else {
        call(global("Date"), "now", []).to_string() +
        call(call(global("Math"), "random", []), "toString", [web(16)])
        .to_string()
        .replace_all(old="0.", new="")
      }
      let id = web("browser-" + random)
      if defined(storage) {
        invoke(storage, "setItem", [web(key), id])
      }
      id
    },
    map_ok=value => value.cast(),
  ) catch {
    _ => "browser"
  }
}

///|
async fn submit_moonpet_json(
  message : String,
  context : String,
  session_id : String,
) -> String noraise {
  let data : Json = {
    "message": message,
    "context": context,
    "session_id": session_id,
  }
  let request = options({
    "method": "POST",
    "headers": { "Content-Type": "application/json" },
    "body": data.stringify(),
  })
  try {
    let promise : @js.Promise[@js.Value] = call(@js.globalThis, "fetch", [
      web("./api/agent/chat"),
      request,
    ]).cast()
    let reply = promise.wait()
    let body : @js.Promise[String] = call(reply, "text", []).cast()
    let raw = body.wait()
    if prop(reply, "ok").cast() {
      return raw
    }
    let fallback = if raw.is_empty() {
      prop(reply, "statusText").to_string()
    } else {
      raw
    }
    let parsed = @json.parse(raw) catch { _ => @json.null }
    let reason = match parsed {
      { "error": String(msg), .. } if !msg.is_empty() => msg
      _ => fallback
    }
    ({ "ok": false, "error": reason } : Json).stringify()
  } catch {
    err =>
      (
        {
          "ok": false,
          "error": "MoonClaw 暂时不可用：" + err.to_string(),
        } : Json).stringify()
  }
}

///|
fn moonpet_context(model : Model) -> String {
  let selected = match model.mode {
    WaterMode => selected_value(model.selected_water)
    PropertyMode => selected_value(model.selected_property)
    ResaleMode => selected_value(model.selected_resale)
    IndustryMode => model.industry_area
  }
  let query = match model.mode {
    WaterMode => model.water_query
    PropertyMode => model.property_query
    ResaleMode => ""
    IndustryMode => model.industry_sector
  }
  "mode=\{mode_value(model.mode)}; selected=\{selected}; visible_query=\{query}"
}

///|
fn moonpet_send_cmd(
  emit : @rabbita.Emit[Msg],
  message : String,
  context : String,
) -> @rabbita.Cmd {
  @rabbita.perform(fn(raw) { emit(MoonpetReplied(raw)) }, async fn() noraise {
    submit_moonpet_json(message, context, browser_moonpet_session_id())
  })
}

///|
fn moonpet_reply_result(raw : String) -> Result[String, String] {
  let parsed = @json.parse(raw) catch {
    _ => return Err("小爪收到的响应无法识别，请稍后重试。")
  }
  guard parsed is Object(fields) else {
    return Err("小爪收到的响应无法识别，请稍后重试。")
  }
  if fields.get("ok") is Some(True) {
    match fields.get("reply") {
      Some(String(reply)) if !reply.trim().is_empty() =>
        Ok(reply.trim().to_owned())
      _ => Err("MoonClaw 已完成查询，但没有返回文字答案。")
    }
  } else {
    match fields.get("error") {
      Some(String(error)) if !error.trim().is_empty() =>
        Err(error.trim().to_owned())
      _ =>
        Err(
          "暂时没连上 MoonClaw。请确认本地 MoonPet 服务和网关已启动。",
        )
    }
  }
}

///|
fn render_moonpet_art() -> @html.Html {
  @html.span(
    class="moonpet-art",
    attrs=@html.Attrs::build().aria_hidden("true"),
    [
      @html.span(class="moonpet-ear moonpet-ear-left", ""),
      @html.span(class="moonpet-ear moonpet-ear-right", ""),
      @html.span(class="moonpet-face", [
        @html.span(class="moonpet-eye moonpet-eye-left", ""),
        @html.span(class="moonpet-eye moonpet-eye-right", ""),
        @html.span(class="moonpet-smile", ""),
      ]),
      @html.span(class="moonpet-mark", "M"),
    ],
  )
}

///|
fn render_moonpet_button(
  emit : @rabbita.Emit[Msg],
  model : Model,
) -> @html.Html {
  @html.button(
    class=if model.moonpet_open { "moonpet is-open" } else { "moonpet" },
    type_="button",
    on_click=emit(ToggleMoonpet),
    attrs=@html.Attrs::build()
      .aria_label("打开小爪，查询 MoonBook")
      .aria_controls("moonpet-panel")
      .aria_expanded(if model.moonpet_open { "true" } else { "false" }),
    [
      render_moonpet_art(),
      @html.span(class="moonpet-label", [
        @html.strong("小爪"),
        @html.span("问问 MoonBook"),
      ]),
    ],
  )
}

///|
fn render_moonpet_messages(
  emit : @rabbita.Emit[Msg],
  model : Model,
) -> @html.Html {
  let bubbles : Array[@html.Html] = []
  if model.moonpet_messages.is_empty() {
    bubbles.push(
      @html.div(class="moonpet-bubble moonpet-bubble-pet", [
        @html.strong("小爪 · MoonClaw"),
        @html.span(
          "我会去问 MoonBook keeper，给你简洁结论和必要的不确定性，不显示内部路径、数据位置或运行细节。",
        ),
      ]),
    )
    bubbles.push(
      @html.div(class="moonpet-prompts", [
        @html.span(class="moonpet-prompts-label", "可以先问"),
        @html.button(
          type_="button",
          on_click=emit(
            MoonpetAsk("这张图里的水系资料可信到什么程度？"),
          ),
          attrs=@html.Attrs::build().disabled(model.moonpet_pending),
          "水系资料可信到什么程度？",
        ),
        @html.button(
          type_="button",
          on_click=emit(
            MoonpetAsk("新房候选里哪些信息还需要复核？"),
          ),
          attrs=@html.Attrs::build().disabled(model.moonpet_pending),
          "哪些房产信息还要复核？",
        ),
        @html.button(
          type_="button",
          on_click=emit(
            MoonpetAsk("MoonBook、keeper 和 MoonClaw 怎么分工？"),
          ),
          attrs=@html.Attrs::build().disabled(model.moonpet_pending),
          "MoonBook 和 MoonClaw 怎么分工？",
        ),
      ]),
    )
  }
  for message in model.moonpet_messages {
    bubbles.push(
      if message.from_user {
        @html.div(class="moonpet-bubble moonpet-bubble-user", message.text)
      } else {
        @html.div(class="moonpet-bubble moonpet-bubble-pet", [
          @html.strong("小爪 · MoonClaw"),
          @html.span(message.text),
        ])
      },
    )
  }
  if model.moonpet_pending {
    bubbles.push(
      @html.div(
        class="moonpet-bubble moonpet-bubble-pet moonpet-thinking",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        [
          @html.span(class="moonpet-thinking-dots", [
            @html.span(""),
            @html.span(""),
            @html.span(""),
          ]),
          @html.span("正在问 keeper…"),
          @html.span("复杂问题可能需要 1—2 分钟"),
        ],
      ),
    )
  }
  @html.div(class="moonpet-thread", bubbles)
}

///|
fn render_moonpet_panel(emit : @rabbita.Emit[Msg], model : Model) -> @html.Html {
  if !model.moonpet_open {
    return @html.nothing
  }
  @html.section(
    id="moonpet-panel",
    class="moonpet-panel",
    attrs=@html.Attrs::build()
      .role("dialog")
      .aria_label("小爪 MoonBook 查询")
      .aria_busy(if model.moonpet_pending { "true" } else { "false" }),
    [
      @html.div(class="moonpet-head", [
        @html.div(class="moonpet-title", [
          render_moonpet_art(),
          @html.span([
            @html.strong("小爪"),
            @html.span("MOONCLAW → MOONBOOK KEEPER"),
          ]),
        ]),
        @html.button(
          class="moonpet-close",
          type_="button",
          on_click=emit(ToggleMoonpet),
          attrs=@html.Attrs::build().aria_label("关闭小爪"),
          "关闭",
        ),
      ]),
      render_moonpet_messages(emit, model),
      if !model.moonpet_error.is_empty() {
        @html.div(
          class="moonpet-error",
          attrs=@html.Attrs::build().role("alert"),
          [
            @html.strong("暂时没有问到 keeper"),
            @html.span(model.moonpet_error),
            @html.span(
              "可以再问一次；如果服务仍不可用，请重启本地小爪服务。",
            ),
          ],
        )
      } else {
        @html.nothing
      },
      @html.div(class="moonpet-composer", [
        @html.label(
          for_="moonpet-input",
          "问 MoonBook 里的水域、房产或证据问题",
        ),
        @html.div(class="moonpet-compose-row", [
          @html.input(
            id="moonpet-input",
            class="moonpet-input",
            value=model.moonpet_draft,
            placeholder="例如：清河的上游记录有什么不确定性？",
            on_input=value => emit(MoonpetDraftChanged(value)),
            attrs=@html.Attrs::build()
              .maxlength(2000)
              .disabled(model.moonpet_pending),
          ),
          @html.button(
            class="moonpet-send",
            type_="button",
            on_click=emit(MoonpetAsk(model.moonpet_draft)),
            attrs=@html.Attrs::build()
              .disabled(
                model.moonpet_pending || model.moonpet_draft.trim().is_empty(),
              )
              .aria_label("让小爪查询 MoonBook"),
            if model.moonpet_pending {
              "查询中"
            } else {
              "问小爪"
            },
          ),
        ]),
      ]),
      @html.p(
        class="moonpet-boundary",
        "只读查询 · 隐藏内部路径与数据位置 · 不会自动修改 MoonBook",
      ),
    ],
  )
}
