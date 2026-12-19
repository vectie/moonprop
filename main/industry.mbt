///|
fn load_industry_cmd(emit : @rabbita.Emit[Msg]) -> @rabbita.Cmd {
  @http.get(dataset_url("industrydata.json")).expect_text(fn(result) {
    emit(LoadedIndustry(result))
  })
}

///|
fn accept_industry(raw : String, model : Model) -> (@rabbita.Cmd, Model) {
  let data = @industry.read_atlas(raw) catch {
    err => {
      println("Industry snapshot rejected: " + err.to_string())
      return (
        @rabbita.none,
        { ..model, industry: None, industry_phase: LoadFailed, },
      )
    }
  }
  industry_update({
    ..model,
    industry: Some(data.map),
    trials: data.trials,
    industry_phase: Ready,
    industry_sector: data.map.focus,
    industry_area: "",
  })
}

///|
fn industry_update(model : Model) -> (@rabbita.Cmd, Model) {
  (
    @cmd.custom_cmd(fn(_) {
      atlas.industry_model = Some(model)
      if defined(atlas.map) && atlas.mode == "industry" {
        draw_industry()
      }
    }),
    model,
  )
}

///|
fn industry_rows(model : Model) -> Array[@industry.Lead] {
  guard model.industry is Some(d) else { return [] }
  d.leads.filter(l => {
    model.industry_sector == "both" || model.industry_sector == l.sector
  })
}

///|
/// Schematic neighborhood anchors only. A district-only row has no marker.
fn draw_industry() -> Unit {
  let layer = group("industry")
  invoke(layer, "clearLayers", [])
  guard atlas.mode == "industry" else { return }
  let points : Array[(String, Double, Double)] = [
    ("科技园区永安路", 40.20, 116.24),
    ("龙域北街", 40.07, 116.30),
    ("未来科学城", 40.13, 116.47),
  ]
  let mut center : Json = [40.135, 116.355]
  let mut zoom = 11
  if atlas.industry_model is Some(model) {
    let rows = industry_rows(model)
    for (area, lat, lng) in points {
      let count = rows.filter(r => r.area == area).length()
      if count == 0 {
        continue
      }
      let active = model.industry_area == area
      if active {
        center = [lat, lng]
        zoom = 13
      }
      let title = "\{area} · \{count} 笔"
      let icon = leaflet("divIcon", [
        options({
          "className": if active {
            "industry-pin active"
          } else {
            "industry-pin"
          },
          "html": title,
          "iconSize": [142, 36],
          "iconAnchor": [71, 18],
        }),
      ])
      let config = options({ "title": title, "alt": title, "keyboard": true })
      config.set_with_string("icon", icon)
      let pin = leaflet("marker", [options([lat, lng]), config])
      invoke(pin, "on", [
        web("click"),
        web(fn(_ : @js.Value) {
          if atlas.industry_click is Some(send) {
            send(area)
          }
        }),
      ])
      attach(pin, layer)
    }
  }
  invoke(atlas.map, "setView", [
    options(center),
    web(zoom),
    options({ "animate": false }),
  ])
}

///|
fn industry_view(emit : @rabbita.Emit[Msg], model : Model) -> Array[@html.Html] {
  if model.industry_phase is LoadFailed {
    return [
      button(
        class="mode-btn",
        type_="button",
        on_click=emit(RetryIndustry),
        "重新加载产业资料",
      ),
    ]
  }
  guard model.industry is Some(data) else { return [] }
  let controls = []
  for
    (key, label) in [
      ("both", "全部"),
      ("semiconductor", "半导体"),
      ("compute-power", "算电协同"),
    ] {
    if data.focus != "both" && data.focus != key {
      continue
    }
    let active = key == model.industry_sector
    controls.push(
      button(
        type_="button",
        class=if active { "mode-btn is-active" } else { "mode-btn" },
        attrs=@html.Attrs::build().aria_pressed(
          if active {
            "true"
          } else {
            "false"
          },
        ),
        on_click=emit(FilterIndustry(key)),
        label,
      ),
    )
  }
  let body = [div(class="industry-filter", controls)]
  if model.industry_area != "" {
    body.push(
      button(
        class="industry-locate",
        type_="button",
        on_click=emit(SelectArea("")),
        "显示全部片区",
      ),
    )
  }
  let rows = industry_rows(model).filter(l => {
    model.industry_area == "" || model.industry_area == l.area
  })
  if rows.is_empty() {
    body.push(
      p(
        class="industry-note",
        "本次快照没有匹配的昌平供应商公告。检索仅覆盖部分公开记录。",
      ),
    )
  }
  for l in rows {
    let source = if l.kind == "reviewed_award" {
      "中国政府采购网 · 人工摘录"
    } else {
      "全国公共资源交易平台 · 自动采集"
    }
    let category = if l.sector == "semiconductor" {
      "半导体"
    } else {
      "算电协同"
    }
    body.push(
      section(class="industry-lead", [
        p(class="industry-note", "\{category} · \{l.published}"),
        h2(l.supplier),
        if l.area == "昌平区" {
          p("昌平区 · 片区待核")
        } else {
          button(
            type_="button",
            class="industry-locate",
            on_click=emit(SelectArea(l.area)),
            if model.industry_area == l.area {
              "取消片区筛选"
            } else {
              "定位 " + l.area
            },
          )
        },
        @html.a(href=l.url, target=Blank, rel="noopener noreferrer", l.title),
        p("中标金额 " + l.amount),
        p(class="industry-note", l.project + " · " + source),
        trials_view(model.trials.filter(t => t.source == l.id)),
      ]),
    )
  }
  body
}

///|
fn trials_view(trials : Array[@industry.Trial]) -> @html.Html {
  if trials.is_empty() {
    return nothing
  }
  let content : Array[@html.Html] = [
    @html.summary("一人服务假说 · 待验证"),
    p(
      class="industry-note",
      "同一公告可被多次引用。工时和报价均为模拟，尚无独立付费证据。",
    ),
  ]
  for t in trials.rev() {
    content.push(
      @html.details([
        @html.summary(
          "\{t.entry} · \{t.hours} 小时 · 试价 \{t.price_cny} 元",
        ),
        p(t.offer),
        p("多用两小时后净额 \{t.stress_cny} 元"),
        strong("现有替代"),
        p(t.alternative),
        strong("待核问题"),
        p(t.next_question),
      ]),
    )
  }
  @html.details(class="industry-trials", content)
}
