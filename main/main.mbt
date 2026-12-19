///| MoonProp water explorer · MoonBit + Rabbita.

///|
using @html {
  aside,
  button,
  div,
  h1,
  h2,
  input,
  label,
  nothing,
  option,
  p,
  section,
  select,
  span,
  strong,
  text,
}

///|
using @rabbita {new}

///|
fn tri_icon(color : String) -> @html.Html {
  span(
    class="tri-ic",
    style=["color: " + color],
    attrs=@html.Attrs::build().aria_hidden("true"),
    "▲",
  )
}

///|
fn dia_icon(color : String) -> @html.Html {
  span(
    class="dia-ic",
    style=["background: " + color],
    attrs=@html.Attrs::build().aria_hidden("true"),
    "",
  )
}

///|
fn tag(value : String) -> @html.Html {
  span(class="tag", value)
}

///|
fn legend_line(style : String, name : String) -> @html.Html {
  div(class="legend-row", [
    span(
      class="legend-swatch",
      style=[style],
      attrs=@html.Attrs::build().aria_hidden("true"),
      "",
    ),
    span(class="legend-name", name),
  ])
}

///|
fn legend_view(data : WaterData) -> @html.Html {
  let order = ["trunk", "river", "canal", "moat", "moat2", "ext"]
  let rows : Array[@html.Html] = []
  order.each(fn(key) {
    match data.categories.get(key) {
      Some(category) => {
        let border_style = if category.dash == "" {
          "border-top: 3px solid \{category.color}"
        } else {
          "border-top: 3px dashed \{category.color}"
        }
        rows.push(legend_line(border_style, category.label))
      }
      None => ()
    }
  })
  rows.push(
    legend_line(
      "background:#A9C6DF;border:1px solid #7FA0C2;height:9px", "湖泊",
    ),
  )
  rows.push(
    div(class="legend-row", [
      span(class="legend-swatch legend-center", [tri_icon("#16456B")]),
      span(class="legend-name", "最终源头"),
    ]),
  )
  rows.push(
    div(class="legend-row", [
      span(class="legend-swatch legend-center", [dia_icon("#0D2F4F")]),
      span(class="legend-name", "再生水补水点"),
    ]),
  )
  section(
    class="legend-panel",
    attrs=@html.Attrs::build().aria_label("地图图例"),
    [div(class="sec-title", "地图图例"), div(class="legend", rows)],
  )
}

///|
fn search_controls(
  emit : @rabbita.Emit[Msg],
  data : WaterData?,
  query : String,
) -> @html.Html {
  div(class="search-block", [
    label(class="search-label", for_="water-search", "查找水体"),
    div(class="search-row", [
      input(
        id="water-search",
        class="search",
        input_type=Search,
        inputmode="search",
        placeholder="输入河流、湖泊或水渠名称",
        value=query,
        read_only=data is None,
        on_input=fn(value) { emit(WaterQueryChanged(value)) },
        attrs=@html.Attrs::build().aria_describedby("search-help search-status"),
      ),
      if query == "" {
        nothing
      } else {
        button(
          class="search-clear",
          type_="button",
          on_click=emit(ClearWaterQuery),
          attrs=@html.Attrs::build().aria_label("清除水体搜索"),
          "清除",
        )
      },
    ]),
    p(
      id="search-help",
      class="search-help",
      "也可以直接点击地图，自动选择最近水体。",
    ),
  ])
}

///|
fn loading_view(emit : @rabbita.Emit[Msg], phase : LoadPhase) -> @html.Html {
  match phase {
    Loading =>
      div(
        class="load-state",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        [
          strong("正在载入水系资料"),
          p("地图底图可以先行浏览。"),
        ],
      )
    LoadFailed =>
      div(
        class="load-state load-error",
        attrs=@html.Attrs::build().role("alert").aria_live("assertive"),
        [
          strong("水系资料未能载入"),
          p("请检查网络或本地文件后重试。"),
          button(
            class="retry-btn",
            type_="button",
            on_click=emit(RetryWater),
            "重新载入",
          ),
        ],
      )
    Ready => nothing
  }
}

///|
fn group_buttons(
  emit : @rabbita.Emit[Msg],
  data : WaterData,
  category : String,
  label_text : String,
  query : String,
) -> @html.Html? {
  let buttons : Array[@html.Html] = []
  data.systems.each(fn(system) {
    if system.cat == category && matches_water_query(system.name, query) {
      buttons.push(
        button(
          class="idx-btn",
          type_="button",
          on_click=emit(SelectWater(system.id, true)),
          [
            span(class="idx-name", system.name),
            span(class="idx-open", "查看"),
          ],
        ),
      )
    }
  })
  if buttons.is_empty() {
    None
  } else {
    Some(
      div(class="idx-group", [
        div(class="idx-label", label_text),
        div(class="idx-items", buttons),
      ]),
    )
  }
}

///|
fn index_results(
  emit : @rabbita.Emit[Msg],
  data : WaterData,
  query : String,
) -> Array[@html.Html] {
  let output : Array[@html.Html] = []
  let count = search_result_count(data, query)
  output.push(
    div(
      id="search-status",
      class="result-status",
      attrs=@html.Attrs::build().role("status").aria_live("polite"),
      if query == "" {
        "可探索 \{count} 个水体"
      } else {
        "“\{query}”找到 \{count} 个水体"
      },
    ),
  )
  if count == 0 {
    output.push(
      div(class="empty-state", [
        strong("没有匹配的水体"),
        p("尝试缩短名称，或清除搜索后从地图选择。"),
        button(
          class="retry-btn",
          type_="button",
          on_click=emit(ClearWaterQuery),
          "查看全部水体",
        ),
      ]),
    )
    return output
  }
  let groups = [
    ("trunk", "主干河流"),
    ("river", "支流河道"),
    ("moat", "护城河与古城水系"),
    ("moat2", "地下盖板河"),
    ("canal", "引水渠道"),
  ]
  groups.each(fn(group) {
    let (category, label_text) = group
    match group_buttons(emit, data, category, label_text, query) {
      Some(group) => output.push(group)
      None => ()
    }
  })
  let lake_buttons : Array[@html.Html] = []
  data.lakes.each(fn(lake) {
    if matches_water_query(lake.name, query) {
      lake_buttons.push(
        button(
          class="idx-btn",
          type_="button",
          on_click=emit(SelectWater(lake.id, true)),
          [span(class="idx-name", lake.name), span(class="idx-open", "查看")],
        ),
      )
    }
  })
  if !lake_buttons.is_empty() {
    output.push(
      div(class="idx-group", [
        div(class="idx-label", "湖泊"),
        div(class="idx-items", lake_buttons),
      ]),
    )
  }
  output
}

///|
fn index_view(
  emit : @rabbita.Emit[Msg],
  data : WaterData?,
  query : String,
  phase : LoadPhase,
) -> Array[@html.Html] {
  let output : Array[@html.Html] = [
    div(class="explorer-intro", [
      strong("从一处水体，读懂它的来路"),
      p(
        "查询北京六环内河流、湖泊与引水渠道，并查看上游关系、最终来源和补水点。",
      ),
    ]),
    search_controls(emit, data, query),
  ]
  match data {
    Some(water) => {
      index_results(emit, water, query).each(fn(item) { output.push(item) })
      output.push(legend_view(water))
    }
    None => output.push(loading_view(emit, phase))
  }
  output
}

///|
fn mark_row(mark : Mark, is_source : Bool) -> @html.Html {
  let icon = if is_source { tri_icon("#16456B") } else { dia_icon("#0D2F4F") }
  let tags : Array[@html.Html] = []
  if mark.virt {
    tags.push(tag("境外示意"))
  } else if mark.external {
    tags.push(tag("六环外"))
  }
  let name_line : Array[@html.Html] = [text(mark.name)]
  tags.each(fn(item) { name_line.push(item) })
  div(class="mark-row", [
    div(class="mark-icon", [icon]),
    div(class="mark-body", [
      div(class="mark-name", name_line),
      if mark.note == "" {
        nothing
      } else {
        div(class="mark-note", mark.note)
      },
    ]),
  ])
}

///|
fn detail_view(
  emit : @rabbita.Emit[Msg],
  data : WaterData,
  entity : Entity,
) -> Array[@html.Html] {
  let output : Array[@html.Html] = []
  output.push(
    div(class="detail-top", [
      button(
        class="back-btn",
        type_="button",
        on_click=emit(ClearWater),
        "返回水系索引",
      ),
      button(
        class="fit-btn",
        type_="button",
        on_click=emit(FitWaterChain),
        "查看完整上游",
      ),
    ]),
  )
  let category_name = if entity.is_lake {
    "湖泊"
  } else {
    data.cat_label(entity.cat)
  }
  let length_text = if !entity.is_lake && entity.km > 0.0 {
    " · 图上 \{entity.km} km"
  } else {
    ""
  }
  output.push(
    section(
      class="detail-summary",
      attrs=@html.Attrs::build().aria_live("polite"),
      [
        div(class="detail-head", [
          h2(
            id="detail-title",
            class="detail-name",
            attrs=@html.Attrs::build().tabindex(-1),
            entity.name,
          ),
          span(class="detail-cat", "\{category_name}\{length_text}"),
        ]),
        if entity.approx {
          div(
            class="approx-note",
            "部分走向或来源为示意；请在用于房产判断前查看数据审查状态。",
          )
        } else {
          nothing
        },
        p(class="detail-desc", entity.desc),
        p(
          class="detail-share",
          "当前水体已写入网址，可通过复制地址分享。",
        ),
      ],
    ),
  )
  if !entity.sources.is_empty() {
    output.push(div(class="sec-title sec-line", "最终来源"))
    entity.sources.each(fn(mark) { output.push(mark_row(mark, true)) })
  }
  if !entity.recharges.is_empty() {
    output.push(div(class="sec-title sec-line", "再生水补水"))
    entity.recharges.each(fn(mark) { output.push(mark_row(mark, false)) })
  }
  if !entity.inflows.is_empty() {
    output.push(div(class="sec-title sec-line", "直接上游汇入"))
    let buttons : Array[@html.Html] = []
    entity.inflows.each(fn(id) {
      match data.entity(id) {
        Some(upstream) =>
          buttons.push(
            button(
              class="link-btn",
              type_="button",
              on_click=emit(SelectWater(id, false)),
              upstream.name,
            ),
          )
        None => ()
      }
    })
    output.push(div(class="link-list", buttons))
  }
  output.push(div(class="sec-title sec-line", "下游去向"))
  output.push(p(class="detail-outflow", entity.outflow))
  let downstream = downstream_of(data, entity.id)
  let downstream_names = downstream
    .iter()
    .filter_map(fn(id) { data.entity(id) })
    .map(fn(item) { item.name })
    .to_array()
  if !downstream_names.is_empty() {
    output.push(
      p(
        class="detail-downs",
        "图上直接下游：" + downstream_names.join("、"),
      ),
    )
  }
  let chain = upstream_chain(data, entity.id)
  let chain_names = chain
    .iter()
    .filter_map(fn(id) { data.entity(id) })
    .map(fn(item) { item.name })
    .to_array()
  if chain_names.length() > 1 {
    output.push(
      div(
        class="sec-title sec-line",
        "稳定展开的溯源链 · \{chain_names.length()} 个水体",
      ),
    )
    output.push(p(class="chain-list", chain_names.join(" ← ")))
  }
  if entity.notes != "" {
    output.push(div(class="sec-title sec-line", "资料备注"))
    output.push(p(class="detail-notes", entity.notes))
  }
  output
}

///|
fn property_loading_view(
  emit : @rabbita.Emit[Msg],
  phase : LoadPhase,
) -> @html.Html {
  match phase {
    Loading =>
      div(
        class="load-state",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        [
          strong("正在载入候选楼盘"),
          p("价格与在售状态会同时显示证据等级。"),
        ],
      )
    LoadFailed =>
      div(
        class="load-state load-error",
        attrs=@html.Attrs::build().role("alert").aria_live("assertive"),
        [
          strong("楼盘资料未能载入"),
          p("请检查本地资料投影后重试。"),
          button(
            class="retry-btn",
            type_="button",
            on_click=emit(RetryProperties),
            "重新载入",
          ),
        ],
      )
    Ready => nothing
  }
}

///|
fn filter_option(value : String, current : String, name : String) -> @html.Html {
  option(value~, selected=value == current, name)
}

///|
fn property_filters(emit : @rabbita.Emit[Msg], model : Model) -> @html.Html {
  div(class="property-filters", [
    div(class="search-block property-search-block", [
      label(
        class="search-label",
        for_="property-search",
        "查找楼盘或板块",
      ),
      div(class="search-row", [
        input(
          id="property-search",
          class="search",
          input_type=Search,
          inputmode="search",
          placeholder="输入楼盘、区域或板块",
          value=model.property_query,
          read_only=model.properties is None,
          on_input=fn(value) { emit(PropertyQueryChanged(value)) },
          attrs=@html.Attrs::build().aria_describedby(
            "property-filter-help property-result-status",
          ),
        ),
        if model.property_query == "" {
          nothing
        } else {
          button(
            class="search-clear",
            type_="button",
            on_click=emit(ClearPropertyQuery),
            attrs=@html.Attrs::build().aria_label("清除楼盘搜索"),
            "清除",
          )
        },
      ]),
    ]),
    div(class="filter-grid", [
      div(class="filter-field filter-wide", [
        label(class="filter-label", for_="district-filter", "区域"),
        select(
          id="district-filter",
          class="filter-control",
          on_change=fn(value) { emit(DistrictChanged(value)) },
          [
            filter_option("", model.district, "全北京"),
            filter_option("海淀区", model.district, "海淀区"),
            filter_option("朝阳区", model.district, "朝阳区"),
            filter_option("丰台区", model.district, "丰台区"),
            filter_option("通州区", model.district, "通州区"),
            filter_option("昌平区", model.district, "昌平区"),
            filter_option("石景山区", model.district, "石景山区"),
            filter_option("房山区", model.district, "房山区"),
            filter_option("门头沟区", model.district, "门头沟区"),
            filter_option("顺义区", model.district, "顺义区"),
            filter_option("大兴区", model.district, "大兴区"),
            filter_option("密云区", model.district, "密云区"),
          ],
        ),
      ]),
      div(class="filter-field", [
        label(class="filter-label", for_="min-area-filter", "最小面积 ㎡"),
        input(
          id="min-area-filter",
          class="filter-control",
          input_type=Number,
          inputmode="numeric",
          min=1,
          max=500,
          step=5,
          value=model.min_area.to_string(),
          on_input=fn(value) { emit(MinAreaChanged(value)) },
        ),
      ]),
      div(class="filter-field", [
        label(class="filter-label", for_="max-total-filter", "最高总价 万"),
        input(
          id="max-total-filter",
          class="filter-control",
          input_type=Number,
          inputmode="numeric",
          min=1,
          max=10000,
          step=50,
          value=model.max_total.to_string(),
          on_input=fn(value) { emit(MaxTotalChanged(value)) },
        ),
      ]),
      div(class="filter-field filter-wide", [
        label(class="filter-label", for_="evidence-filter", "证据状态"),
        select(
          id="evidence-filter",
          class="filter-control",
          on_change=fn(value) { emit(EvidenceChanged(value)) },
          [
            filter_option("all", model.evidence, "全部（含冲突）"),
            filter_option(
              "exclude-conflicts",
              model.evidence,
              "排除已知冲突",
            ),
            filter_option(
              "partially-verified",
              model.evidence,
              "仅部分核验",
            ),
          ],
        ),
      ]),
    ]),
    p(
      id="property-filter-help",
      class="search-help filter-help",
      "筛选按区间是否可能相交，不代表存在一套同时满足条件的可售房源。",
    ),
  ])
}

///|
fn price_text(project : PropertyProject) -> String {
  if project.price_min_wan_sqm == project.price_max_wan_sqm {
    "\{project.price_min_wan_sqm} 万/㎡"
  } else {
    "\{project.price_min_wan_sqm}—\{project.price_max_wan_sqm} 万/㎡"
  }
}

///|
fn property_card(
  emit : @rabbita.Emit[Msg],
  project : PropertyProject,
) -> @html.Html {
  button(
    class="property-card",
    type_="button",
    on_click=emit(SelectProperty(project.id)),
    attrs=@html.Attrs::build().aria_label(
      "查看 \{project.display_name}，\{project.district}\{project.submarket}",
    ),
    [
      div(class="property-card-top", [
        div(
          class="property-card-place",
          "\{project.district} · \{project.submarket}",
        ),
        span(
          class="evidence-badge evidence-" + project.verification_status,
          evidence_label(project.verification_status),
        ),
      ]),
      div(class="property-card-name", project.display_name),
      div(class="property-card-price", [
        strong("\{project.total_min_wan}—\{project.total_max_wan} 万"),
        span(price_text(project)),
      ]),
      div(
        class="property-card-meta",
        "\{project.area_min_sqm}—\{project.area_max_sqm}㎡ · 来源称\{project.claimed_launch}入市",
      ),
    ],
  )
}

///|
fn property_launch_legend() -> @html.Html {
  div(
    class="property-launch-legend",
    attrs=@html.Attrs::build().aria_label("开盘年份颜色图例"),
    [
      span(class="property-legend-title", "玻璃罩颜色"),
      span(class="property-launch-key", [
        span(class="property-launch-swatch launch-2024", ""),
        span("2024"),
      ]),
      span(class="property-launch-key", [
        span(class="property-launch-swatch launch-2025", ""),
        span("2025"),
      ]),
      span(class="property-launch-key", [
        span(class="property-launch-swatch launch-2026", ""),
        span("2026"),
      ]),
      span(class="property-launch-key", [
        span(class="property-launch-swatch launch-not-opened", ""),
        span("尚未开盘"),
      ]),
      span(class="property-launch-key", [
        span(class="property-launch-swatch launch-other", ""),
        span("其他/待核"),
      ]),
    ],
  )
}

///|
fn property_index_view(
  emit : @rabbita.Emit[Msg],
  model : Model,
) -> Array[@html.Html] {
  let output : Array[@html.Html] = [
    div(class="explorer-intro property-intro", [
      strong("先缩小候选范围，再检查证据"),
      p(
        "34个候选项目已用百度地图 POI 重新定位。彩色玻璃范围用于快速识别，不是宗地红线。",
      ),
    ]),
    property_launch_legend(),
    property_filters(emit, model),
  ]
  match model.properties {
    Some(data) => {
      let ids = property_result_ids(
        data,
        model.property_query,
        model.district,
        model.min_area,
        model.max_total,
        model.evidence,
      )
      output.push(
        div(
          id="property-result-status",
          class="result-status property-result-status",
          attrs=@html.Attrs::build().role("status").aria_live("polite"),
          "找到 \{ids.length()} 个候选项目 · 百度 POI 定位",
        ),
      )
      if ids.is_empty() {
        output.push(
          div(class="empty-state", [
            strong("没有候选项目相交"),
            p(
              "可放宽面积或总价，切换区域，或将证据状态改为全部。",
            ),
          ]),
        )
      } else {
        let cards : Array[@html.Html] = []
        ids.each(fn(id) {
          match data.find_project(id) {
            Some(project) => cards.push(property_card(emit, project))
            None => ()
          }
        })
        output.push(div(class="property-list", cards))
      }
    }
    None => output.push(property_loading_view(emit, model.property_phase))
  }
  output
}

///|
fn claim_row(label_text : String, value : String) -> @html.Html {
  div(class="claim-row", [span(class="claim-label", label_text), strong(value)])
}

///|
fn dossier_fact_section(
  title_text : String,
  facts : Array[PropertyDossierFact],
) -> @html.Html {
  let rows : Array[@html.Html] = []
  facts.each(fn(fact) {
    rows.push(
      div(class="dossier-fact-row", [
        span(class="dossier-fact-label", fact.label),
        strong(class="dossier-fact-value", fact.value),
        span(
          class="dossier-evidence dossier-evidence-" + fact.evidence,
          dossier_evidence_label(fact.evidence),
        ),
      ]),
    )
  })
  section(class="dossier-section", [
    div(class="dossier-section-title", title_text),
    div(class="dossier-facts", rows),
  ])
}

///|
fn dossier_timeline(dossier : PropertyDossier) -> @html.Html {
  let rows : Array[@html.Html] = []
  dossier.timeline.each(fn(item) {
    rows.push(
      div(class="dossier-timeline-row", [
        div(class="dossier-timeline-date", item.date),
        div(class="dossier-timeline-body", [strong(item.event), p(item.detail)]),
        span(
          class="dossier-evidence dossier-evidence-" + item.evidence,
          dossier_evidence_label(item.evidence),
        ),
      ]),
    )
  })
  section(class="dossier-section", [
    div(class="dossier-section-title", "时间线"),
    div(class="dossier-timeline", rows),
  ])
}

///|
fn dossier_text_section(
  title_text : String,
  items : Array[String],
  kind : String,
) -> @html.Html {
  let rows : Array[@html.Html] = []
  items.each(fn(item) {
    rows.push(
      div(class="dossier-note dossier-note-" + kind, [
        span(
          class="dossier-note-mark",
          attrs=@html.Attrs::build().aria_hidden("true"),
          "",
        ),
        p(item),
      ]),
    )
  })
  section(class="dossier-section", [
    div(class="dossier-section-title", title_text),
    div(class="dossier-notes", rows),
  ])
}

///|
fn property_dossier_view(dossier : PropertyDossier) -> @html.Html {
  div(class="property-dossier", [
    div(
      class="sec-title sec-line",
      "项目研究档案 · v" + dossier.format_version,
    ),
    p(class="dossier-overview", dossier.overview),
    dossier_fact_section("项目基础", dossier.project_facts),
    dossier_fact_section("土地与规划", dossier.land_planning),
    dossier_fact_section("位置与通勤", dossier.location_access),
    dossier_fact_section("产品与户型", dossier.product),
    dossier_timeline(dossier),
    dossier_text_section("初步观察", dossier.strengths, "strength"),
    dossier_text_section("风险与待核", dossier.risks, "risk"),
    dossier_text_section("下一步核验", dossier.next_checks, "check"),
  ])
}

///|
fn property_detail_view(
  emit : @rabbita.Emit[Msg],
  project : PropertyProject,
) -> Array[@html.Html] {
  [
    div(class="detail-top property-detail-top", [
      button(
        class="back-btn",
        type_="button",
        on_click=emit(ClearProperty),
        "返回筛选结果",
      ),
      span(
        class="evidence-badge evidence-" + project.verification_status,
        evidence_label(project.verification_status),
      ),
    ]),
    section(class="detail-summary property-summary", [
      div(class="detail-head", [
        h2(
          id="property-detail-title",
          class="detail-name",
          attrs=@html.Attrs::build().tabindex(-1),
          project.display_name,
        ),
        span(class="detail-cat", "\{project.district} · \{project.submarket}"),
      ]),
      p(class="detail-desc", project.summary),
      div(class="approx-note evidence-note", project.verification_note),
      p(
        class="detail-share",
        "当前项目和筛选条件已写入网址；中心点来自百度 POI 转换坐标。",
      ),
    ]),
    property_launch_legend(),
    div(class="sec-title sec-line", "位置核验 · 2026-08-08"),
    div(class="claim-table location-table", [
      claim_row("百度结果", location_match_label(project.location_match)),
      claim_row("地图地址", project.address),
      claim_row("坐标处理", project.coordinate_conversion),
    ]),
    p(
      class="approx-note location-boundary-note",
      "彩色玻璃罩以 POI 中心绘制180米视觉半径，不代表官方宗地、建筑轮廓或入口边界。营销中心及名称冲突记录仍需现场复核。",
    ),
    div(class="sec-title sec-line", "来源声明 · 快照 2026-08-08"),
    div(class="claim-table", [
      claim_row("开发商", project.developer),
      claim_row("参考单价", price_text(project)),
      claim_row(
        "面积区间",
        "\{project.area_min_sqm}—\{project.area_max_sqm}㎡",
      ),
      claim_row(
        "总价区间",
        "\{project.total_min_wan}—\{project.total_max_wan}万元",
      ),
      claim_row("声称入市", project.claimed_launch),
      claim_row("声称状态", project.claimed_status),
    ]),
    div(class="sec-title sec-line", "户型声明"),
    p(class="detail-outflow", project.layout_claim),
    match project.dossier {
      Some(dossier) => property_dossier_view(dossier)
      None => nothing
    },
    div(class="sec-title sec-line", "使用边界"),
    p(
      class="detail-notes",
      "这是一条候选记录，不是推荐或实时房源。签约前需在北京市住建委项目查询中核对项目、预售证、楼栋和房屋状态，并向销售方核验价格、朝向、交付与合同条款。",
    ),
  ]
}

///|
fn resale_loading_view(
  emit : @rabbita.Emit[Msg],
  phase : LoadPhase,
) -> @html.Html {
  match phase {
    Loading =>
      div(
        class="load-state",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        [
          strong("正在载入二手小区"),
          p("仅绘制2016年及以后竣工线索。"),
        ],
      )
    LoadFailed =>
      div(
        class="load-state load-error",
        attrs=@html.Attrs::build().role("alert").aria_live("assertive"),
        [
          strong("二手小区资料未能载入"),
          p("请检查本地资料投影后重试。"),
          button(
            class="retry-btn",
            type_="button",
            on_click=emit(RetryResale),
            "重新载入",
          ),
        ],
      )
    Ready => nothing
  }
}

///|
fn resale_year_legend() -> @html.Html {
  div(
    class="resale-year-legend",
    attrs=@html.Attrs::build().aria_label("竣工年份颜色图例"),
    [
      span(class="property-legend-title", "点位颜色 · 合格竣工年"),
      span(class="resale-year-key resale-year-2016", "2016"),
      span(class="resale-year-key resale-year-2018", "2018"),
      span(class="resale-year-key resale-year-2020", "2020"),
      span(class="resale-year-key resale-year-2022", "2022+"),
      span(class="resale-mixed-key", "双环＝含2016年前部分"),
    ],
  )
}

///|
fn resale_card(
  emit : @rabbita.Emit[Msg],
  community : ResaleCommunity,
) -> @html.Html {
  button(
    class="property-card resale-card",
    type_="button",
    on_click=emit(SelectResale(community.id)),
    attrs=@html.Attrs::build().aria_label(
      "查看 \{community.name}，合格竣工年\{completion_years_text(community.qualifying_completion_years)}",
    ),
    [
      div(class="property-card-top", [
        div(
          class="property-card-place",
          "\{community.district} · \{community.submarket}",
        ),
        span(
          class=if community.is_mixed_year() {
            "evidence-badge resale-mixed-badge"
          } else {
            "evidence-badge resale-year-badge"
          },
          if community.is_mixed_year() {
            "部分符合"
          } else {
            "全部所报年份符合"
          },
        ),
      ]),
      div(class="property-card-name", community.name),
      div(class="resale-card-years", [
        strong(completion_years_text(community.qualifying_completion_years)),
        span("年竣工部分"),
      ]),
      div(
        class="property-card-meta",
        if community.is_mixed_year() {
          "排除：" +
          completion_years_text(community.excluded_completion_years) +
          "年 · 楼栋待对应"
        } else {
          resale_location_label(community.location_precision)
        },
      ),
    ],
  )
}

///|
fn resale_index_view(
  emit : @rabbita.Emit[Msg],
  model : Model,
) -> Array[@html.Html] {
  let output : Array[@html.Html] = [
    div(class="explorer-intro resale-intro", [
      strong("只看2016年及以后竣工部分"),
      p(
        "当前为已核录候选，不是全北京完整清单。已完成全市16区分区检索补录；若同一小区跨年份，双环点位只代表小区位置，不代表整区合格。",
      ),
    ]),
    resale_year_legend(),
  ]
  match model.resale {
    Some(data) => {
      output.push(
        div(
          class="result-status property-result-status",
          attrs=@html.Attrs::build().role("status").aria_live("polite"),
          "已绘制 \{data.communities.length()} 个小区/分期 · \{data.district_count()} 区 · 2016—2023",
        ),
      )
      let cards : Array[@html.Html] = []
      data.communities.each(fn(community) {
        cards.push(resale_card(emit, community))
      })
      output.push(div(class="property-list resale-list", cards))
    }
    None => output.push(resale_loading_view(emit, model.resale_phase))
  }
  output
}

///|
fn resale_detail_view(
  emit : @rabbita.Emit[Msg],
  community : ResaleCommunity,
) -> Array[@html.Html] {
  let address = if community.address == "" {
    "来源未给出详细地址"
  } else {
    community.address
  }
  [
    div(class="detail-top property-detail-top", [
      button(
        class="back-btn",
        type_="button",
        on_click=emit(ClearResale),
        "返回二手小区",
      ),
      span(
        class=if community.is_mixed_year() {
          "evidence-badge resale-mixed-badge"
        } else {
          "evidence-badge resale-year-badge"
        },
        resale_evidence_label(community.evidence_status),
      ),
    ]),
    section(class="detail-summary property-summary resale-summary", [
      div(class="detail-head", [
        h2(
          id="resale-detail-title",
          class="detail-name",
          attrs=@html.Attrs::build().tabindex(-1),
          community.name,
        ),
        span(
          class="detail-cat",
          "\{community.district} · \{community.submarket}",
        ),
      ]),
      p(
        class="resale-detail-years",
        "纳入：" +
        completion_years_text(community.qualifying_completion_years) +
        "年竣工部分",
      ),
      if community.is_mixed_year() {
        p(
          class="approx-note resale-scope-warning",
          "排除：" +
          completion_years_text(community.excluded_completion_years) +
          "年竣工部分。当前来源没有把年份对应到具体楼栋。",
        )
      } else {
        nothing
      },
      p(class="detail-desc", community.qualifying_scope_note),
    ]),
    resale_year_legend(),
    div(class="sec-title sec-line", "竣工年份边界"),
    div(class="claim-table", [
      claim_row(
        "来源所报年份",
        completion_years_text(community.reported_completion_years),
      ),
      claim_row(
        "本平台纳入",
        completion_years_text(community.qualifying_completion_years),
      ),
      claim_row(
        "明确排除",
        if community.excluded_completion_years.is_empty() {
          "无"
        } else {
          completion_years_text(community.excluded_completion_years)
        },
      ),
    ]),
    div(class="sec-title sec-line", "地图定位"),
    div(class="claim-table location-table", [
      claim_row("来源地址", address),
      claim_row(
        "点位精度",
        resale_location_label(community.location_precision),
      ),
      claim_row("地图匹配", community.location_evidence_name),
    ]),
    p(
      class="approx-note location-boundary-note",
      "点位只用于在地图上定位小区，不是宗地、入口、楼栋或合格年份建筑边界。道路/板块近似点仍需进一步核准。",
    ),
    div(class="sec-title sec-line", "使用边界"),
    p(
      class="detail-notes",
      "这是小区级候选，不是实时在售房源。平台只按竣工年份筛选，不使用装修、翻新、开盘、交付、挂牌或房本日期。进入单套房源前仍需核对所在楼栋的实际竣工年份。",
    ),
  ]
}

///|
fn map_status(phase : LoadPhase, mode : ExplorerMode) -> @html.Html {
  let loading_label = match mode {
    WaterMode => "正在加载水系图层…"
    PropertyMode => "正在加载新房候选…"
    ResaleMode => "正在加载二手小区…"
    IndustryMode => "正在加载昌平供应商…"
  }
  let failure_label = match mode {
    WaterMode => "水系图层暂不可用"
    PropertyMode => "新房候选图层暂不可用"
    ResaleMode => "二手小区图层暂不可用"
    IndustryMode => "供应商快照校验失败或暂不可用"
  }
  match phase {
    Loading =>
      div(
        class="map-state",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        loading_label,
      )
    LoadFailed =>
      div(
        class="map-state map-state-error",
        attrs=@html.Attrs::build().role("alert"),
        failure_label,
      )
    Ready => nothing
  }
}

///|
fn view(emit : @rabbita.Emit[Msg], model : Model) -> @html.Html {
  let content : Array[@html.Html] = match model.mode {
    IndustryMode => industry_view(emit, model)
    WaterMode =>
      match (model.water, model.selected_water) {
        (Some(data), Some(id)) =>
          match data.entity(id) {
            Some(entity) => detail_view(emit, data, entity)
            None =>
              index_view(
                emit,
                model.water,
                model.water_query,
                model.water_phase,
              )
          }
        _ => index_view(emit, model.water, model.water_query, model.water_phase)
      }
    PropertyMode =>
      match (model.properties, model.selected_property) {
        (Some(data), Some(id)) =>
          match data.find_project(id) {
            Some(project) => property_detail_view(emit, project)
            None => property_index_view(emit, model)
          }
        _ => property_index_view(emit, model)
      }
    ResaleMode =>
      match (model.resale, model.selected_resale) {
        (Some(data), Some(id)) =>
          match data.find_community(id) {
            Some(community) => resale_detail_view(emit, community)
            None => resale_index_view(emit, model)
          }
        _ => resale_index_view(emit, model)
      }
  }
  let is_water = model.mode is WaterMode
  let is_property = model.mode is PropertyMode
  let is_resale = model.mode is ResaleMode
  let is_industry = model.mode is IndustryMode
  let phase = match model.mode {
    WaterMode => model.water_phase
    PropertyMode => model.property_phase
    ResaleMode => model.resale_phase
    IndustryMode => model.industry_phase
  }
  div(class="layout", [
    aside(
      id="explorer-panel",
      class="side",
      attrs=@html.Attrs::build().aria_label(
        if is_water {
          "MoonProp 水体检索与溯源详情"
        } else if is_property {
          "MoonProp 新房候选筛选与证据详情"
        } else if is_industry {
          "昌平产业地图与供应商公告"
        } else {
          "MoonProp 二手小区竣工年份详情"
        },
      ),
      [
        div(class="side-head", [
          div(
            class="product-line",
            if is_water {
              "MOONPROP / WATER"
            } else if is_property {
              "MOONPROP / NEW HOME"
            } else if is_industry {
              "MOONPROP / INDUSTRY"
            } else {
              "MOONPROP / RESALE"
            },
          ),
          h1(
            class="title",
            if is_water {
              "北京水域图谱"
            } else if is_property {
              "北京新房候选"
            } else if is_industry {
              "昌平产业地图"
            } else {
              "北京二手小区"
            },
          ),
          p(
            class="slogan",
            if is_water {
              "搜索水体，理解它的上游与来源"
            } else if is_property {
              "按预算与面积筛选，再检查每条证据"
            } else if is_industry {
              "昌平供应商 · 全国采购方 · 一人公司研究"
            } else {
              "只纳入2016年及以后竣工的部分"
            },
          ),
          if phase is Ready {
            span(
              class="dataset-badge",
              if is_water {
                "55 条记录 · 52 个可检索水体 · v1.0"
              } else if is_property {
                "34 个百度定位项目 · 11 区 · v1.4 档案"
              } else if is_industry {
                match model.industry {
                  Some(d) => "公告样本 · " + d.as_of
                  None => "暂无快照"
                }
              } else {
                match model.resale {
                  Some(data) =>
                    "\{data.communities.length()} 个候选 · \{data.district_count()} 区 · 2016+"
                  None => "二手候选 · 2016+"
                }
              },
            )
          } else {
            span(
              class="dataset-badge",
              if phase is LoadFailed {
                "资料不可用"
              } else {
                "资料连接中"
              },
            )
          },
          div(
            class="mode-switch",
            attrs=@html.Attrs::build()
              .role("group")
              .aria_label("选择探索资料"),
            [
              button(
                class=if is_water { "mode-btn is-active" } else { "mode-btn" },
                type_="button",
                on_click=emit(SwitchMode("water")),
                attrs=@html.Attrs::build().aria_pressed(
                  if is_water {
                    "true"
                  } else {
                    "false"
                  },
                ),
                "水域",
              ),
              button(
                class=if is_property {
                  "mode-btn is-active"
                } else {
                  "mode-btn"
                },
                type_="button",
                on_click=emit(SwitchMode("property")),
                attrs=@html.Attrs::build().aria_pressed(
                  if is_property {
                    "true"
                  } else {
                    "false"
                  },
                ),
                "新房候选",
              ),
              button(
                class=if is_resale { "mode-btn is-active" } else { "mode-btn" },
                type_="button",
                on_click=emit(SwitchMode("resale")),
                attrs=@html.Attrs::build().aria_pressed(
                  if is_resale {
                    "true"
                  } else {
                    "false"
                  },
                ),
                "二手小区",
              ),
              button(
                class=if is_industry {
                  "mode-btn is-active"
                } else {
                  "mode-btn"
                },
                type_="button",
                on_click=emit(SwitchMode("industry")),
                attrs=@html.Attrs::build().aria_pressed(
                  if is_industry {
                    "true"
                  } else {
                    "false"
                  },
                ),
                "昌平产业",
              ),
              @html.a(
                class="mode-btn chain-link",
                href="semiconductors/index.html",
                escape=true,
                "全国半导体",
              ),
            ],
          ),
        ]),
        div(class="side-rule", ""),
        div(class="side-body", content),
        div(class="side-foot", [
          p(
            class="foot-note",
            if is_water {
              "范围限北京六环内及邻近衔接段。水系几何与来源描述仍含待审查、近似和示意记录；本图不是工程测绘或房产决策依据。"
            } else if is_property {
              "楼盘数据是2026-08-08来源快照；价格、库存和朝向均需复核。中心点来自百度 POI，彩色范围不是宗地红线。"
            } else if is_industry {
              "按公告供应商地址归区。标记仅示意片区，不代表厂址。中标金额不证明结算或另购服务的意愿。"
            } else {
              "二手小区是2026-08-09候选快照；道路/板块近似点不代表楼栋位置。混合年份小区必须继续核对具体楼栋。"
            },
          ),
          p(
            class="foot-note foot-tech",
            if is_industry {
              "MoonFind 公开资料 · MoonTown 研究站"
            } else {
              "MoonBook 数据 · MoonBit / Rabbita 界面"
            },
          ),
        ]),
      ],
    ),
    div(
      class=if is_water {
        "mapwrap"
      } else if is_property {
        "mapwrap property-mode"
      } else if is_industry {
        "mapwrap industry-mode"
      } else {
        "mapwrap resale-mode"
      },
      [
        div(
          id="water-map",
          class="mapfill",
          attrs=@html.Attrs::build()
            .role("region")
            .aria_label(
              if is_water {
                "北京六环水系交互地图；点击地图可选择最近水体"
              } else if is_property {
                "北京新房候选地图；项目中心来自百度 POI，彩色范围为视觉示意"
              } else if is_industry {
                "昌平供应商片区示意图，选择标记筛选公告"
              } else {
                "北京2016年及以后竣工二手小区候选地图；双环表示同小区含更早年份部分"
              },
            ),
          "",
        ),
        map_status(phase, model.mode),
      ],
    ),
    render_moonpet_button(emit, model),
    render_moonpet_panel(emit, model),
  ])
}

///|
priv struct AppModel(Model)

///|
impl Eq for AppModel with fn equal(_, _) {
  false
}

///|
fn main {
  new(() => {
    let (model, emit) = @rabbita.create_state(
      AppModel(initial_model()),
      update=(model, message, emit) => {
        let (command, next) = update(emit, message, model.0)
        (AppModel(next), command)
      },
      subscriptions=(model, emit) => subscribe(emit, model.0),
    )
    model.map(model => view(emit, model.0))
  }).mount("app")
}
