///| MoonProp application state, effects, dual-domain routing, and loading.

///|
enum LoadPhase {
  Loading
  Ready
  LoadFailed
}

///|
enum ExplorerMode {
  WaterMode
  PropertyMode
  ResaleMode
  IndustryMode
}

///|
struct Model {
  industry : @industry.MapData?
  trials : Array[@industry.Trial]
  industry_phase : LoadPhase
  industry_sector : String
  industry_area : String
  water : WaterData?
  properties : PropertyData?
  resale : ResaleData?
  selected_water : String?
  selected_property : String?
  selected_resale : String?
  water_query : String
  property_query : String
  district : String
  min_area : Int32
  max_total : Int32
  evidence : String
  mode : ExplorerMode
  water_phase : LoadPhase
  property_phase : LoadPhase
  resale_phase : LoadPhase
  moonpet_open : Bool
  moonpet_draft : String
  moonpet_pending : Bool
  moonpet_error : String
  moonpet_messages : Array[MoonpetMessage]
}

///|
enum Msg {
  LoadedIndustry(Result[String, Error])
  FilterIndustry(String)
  SelectArea(String)
  RetryIndustry
  LoadedWater(Result[String, Error])
  LoadedProperties(Result[String, Error])
  LoadedResale(Result[String, Error])
  MapClicked(Double, Double)
  SelectWater(String, Bool)
  FitWaterChain
  ClearWater
  WaterQueryChanged(String)
  ClearWaterQuery
  RetryWater
  SelectProperty(String)
  ClearProperty
  SelectResale(String)
  ClearResale
  PropertyQueryChanged(String)
  ClearPropertyQuery
  RetryProperties
  RetryResale
  DistrictChanged(String)
  MinAreaChanged(String)
  MaxTotalChanged(String)
  EvidenceChanged(String)
  SwitchMode(String)
  ToggleMoonpet
  MoonpetDraftChanged(String)
  MoonpetAsk(String)
  MoonpetReplied(String)
  RouteChanged(
    String,
    String,
    String,
    String,
    String,
    String,
    String,
    String,
    String,
  )
}

///|
suberror InitKey

///|
suberror ClickKey

///|
suberror PropertyClickKey

///|
suberror ResaleClickKey

///|
suberror RouteKey

///|
fn decode_water_data(raw : String) -> WaterData? {
  try @json.from_json(@json.parse(raw)) catch {
    _ => None
  } noraise {
    decoded => Some(decoded)
  }
}

///|
fn decode_property_data(raw : String) -> PropertyData? {
  try @json.from_json(@json.parse(raw)) catch {
    _ => None
  } noraise {
    decoded => Some(decoded)
  }
}

///|
fn decode_resale_data(raw : String) -> ResaleData? {
  try @json.from_json(@json.parse(raw)) catch {
    _ => None
  } noraise {
    decoded => Some(decoded)
  }
}

///|
fn selected_value(selected : String?) -> String {
  match selected {
    Some(id) => id
    None => ""
  }
}

///|
fn route_selected(value : String) -> String? {
  if value == "" {
    None
  } else {
    Some(value)
  }
}

///|
fn mode_value(mode : ExplorerMode) -> String {
  match mode {
    WaterMode => "water"
    PropertyMode => "property"
    ResaleMode => "resale"
    IndustryMode => "industry"
  }
}

///|
fn route_mode(value : String) -> ExplorerMode {
  match value {
    "property" => PropertyMode
    "resale" => ResaleMode
    "industry" => IndustryMode
    _ => WaterMode
  }
}

///|
fn normalize_evidence(value : String) -> String {
  match value {
    "partially-verified" | "exclude-conflicts" => value
    _ => "all"
  }
}

///|
fn parse_positive(value : String, fallback : Int32) -> Int32 {
  try @string.parse_int(value) catch {
    _ => fallback
  } noraise {
    parsed => if parsed > 0 { parsed } else { fallback }
  }
}

///|
fn dataset_url(name : String) -> String {
  if !defined(global("location")) {
    return "./" + name
  }
  let url : @js.Value = @js.globalThis.new_with_string("URL", [
    web("./" + name),
    prop(global("location"), "href"),
  ])
  url.get_with_string("href")
}

///|
fn load_water_cmd(emit : @rabbita.Emit[Msg]) -> @rabbita.Cmd {
  @http.get(dataset_url("waterdata.json")).expect_text(fn(result) {
    emit(LoadedWater(result))
  })
}

///|
fn load_properties_cmd(emit : @rabbita.Emit[Msg]) -> @rabbita.Cmd {
  @http.get(dataset_url("propertydata.json")).expect_text(fn(result) {
    emit(LoadedProperties(result))
  })
}

///|
fn load_resale_cmd(emit : @rabbita.Emit[Msg]) -> @rabbita.Cmd {
  @http.get(dataset_url("resaledata.json")).expect_text(fn(result) {
    emit(LoadedResale(result))
  })
}

///|
fn route_cmd(model : Model, push : Bool) -> @rabbita.Cmd {
  @cmd.custom_cmd(fn(_) {
    glue_update_route(
      mode_value(model.mode),
      model.water_query,
      selected_value(model.selected_water),
      model.property_query,
      selected_value(model.selected_property),
      model.district,
      model.min_area.to_string(),
      model.max_total.to_string(),
      model.evidence,
      push,
    )
  })
}

///|
fn panel_cmd(mode : String) -> @rabbita.Cmd {
  @cmd.custom_cmd(fn(_) { glue_panel_transition(mode) })
}

///|
fn mode_cmd(mode : ExplorerMode) -> @rabbita.Cmd {
  @cmd.custom_cmd(fn(_) { glue_set_mode(mode_value(mode)) })
}

///|
fn water_select_effect(
  data : WaterData,
  id : String,
  snap : (Double, Double)?,
  fit : Bool,
) -> @rabbita.Cmd {
  let chain = upstream_chain(data, id)
  let cj = chain_json(chain)
  let (la, ln, hs) = match snap {
    Some((a, b)) => (a, b, true)
    None => (0.0, 0.0, false)
  }
  let cmds : Array[@rabbita.Cmd] = [
    @cmd.custom_cmd(fn(_) { glue_select(id, cj, la, ln, hs) }),
  ]
  if fit {
    match chain_bounds(data, chain) {
      Some((a, b, c, d)) =>
        cmds.push(@cmd.custom_cmd(fn(_) { glue_fit(a, b, c, d) }))
      None => ()
    }
  }
  @cmd.batch(cmds)
}

///|
fn property_filter_cmd(data : PropertyData, model : Model) -> @rabbita.Cmd {
  let ids = property_result_ids(
    data,
    model.property_query,
    model.district,
    model.min_area,
    model.max_total,
    model.evidence,
  )
  let raw = string_array_json(ids)
  @cmd.custom_cmd(fn(_) { glue_filter_properties(raw) })
}

///|
fn property_select_cmd(id : String) -> @rabbita.Cmd {
  @cmd.custom_cmd(fn(_) { glue_select_property(id) })
}

///|
fn resale_select_cmd(id : String) -> @rabbita.Cmd {
  @cmd.custom_cmd(fn(_) { glue_select_resale(id) })
}

///|
fn accept_water(raw : String, model : Model) -> (@rabbita.Cmd, Model) {
  match decode_water_data(raw) {
    Some(data) => {
      let commands : Array[@rabbita.Cmd] = [
        @cmd.custom_cmd(fn(_) { load_water_map(data) }),
      ]
      let selected = match model.selected_water {
        Some(id) =>
          match data.entity(id) {
            Some(_) => {
              if model.mode is WaterMode {
                commands.push(water_select_effect(data, id, None, false))
              }
              Some(id)
            }
            None => None
          }
        None => None
      }
      (
        @cmd.batch(commands),
        {
          ..model,
          water: Some(data),
          selected_water: selected,
          water_phase: Ready,
        },
      )
    }
    None => (@rabbita.none, { ..model, water: None, water_phase: LoadFailed, })
  }
}

///|
fn accept_properties(raw : String, model : Model) -> (@rabbita.Cmd, Model) {
  match decode_property_data(raw) {
    Some(data) => {
      let selected = match model.selected_property {
        Some(id) =>
          if data.find_project(id) is Some(_) {
            Some(id)
          } else {
            None
          }
        None => None
      }
      let next = {
        ..model,
        properties: Some(data),
        selected_property: selected,
        property_phase: Ready,
      }
      let commands : Array[@rabbita.Cmd] = [
        @cmd.custom_cmd(fn(_) { load_property_map(data) }),
        property_filter_cmd(data, next),
        mode_cmd(next.mode),
      ]
      if next.mode is PropertyMode {
        match selected {
          Some(id) => commands.push(property_select_cmd(id))
          None => ()
        }
      }
      (@cmd.batch(commands), next)
    }
    None =>
      (
        @rabbita.none,
        { ..model, properties: None, property_phase: LoadFailed, },
      )
  }
}

///|
fn accept_resale(raw : String, model : Model) -> (@rabbita.Cmd, Model) {
  match decode_resale_data(raw) {
    Some(data) => {
      let selected = match model.selected_resale {
        Some(id) =>
          if data.find_community(id) is Some(_) {
            Some(id)
          } else {
            None
          }
        None => None
      }
      let next = {
        ..model,
        resale: Some(data),
        selected_resale: selected,
        resale_phase: Ready,
      }
      let commands : Array[@rabbita.Cmd] = [
        @cmd.custom_cmd(fn(_) { load_resale_map(data) }),
        mode_cmd(next.mode),
      ]
      if next.mode is ResaleMode {
        match selected {
          Some(id) => commands.push(resale_select_cmd(id))
          None => ()
        }
      }
      (@cmd.batch(commands), next)
    }
    None =>
      (@rabbita.none, { ..model, resale: None, resale_phase: LoadFailed, })
  }
}

///|
fn apply_route(
  mode_raw : String,
  water_query : String,
  water_selected_raw : String,
  property_query : String,
  property_selected_raw : String,
  district : String,
  min_area_raw : String,
  max_total_raw : String,
  evidence_raw : String,
  model : Model,
) -> (@rabbita.Cmd, Model) {
  let mode = route_mode(mode_raw)
  let requested_water = route_selected(water_selected_raw)
  let requested_property = route_selected(property_selected_raw)
  let selected_water = match (model.water, requested_water) {
    (Some(data), Some(id)) =>
      if data.entity(id) is Some(_) {
        Some(id)
      } else {
        None
      }
    (None, value) => value
    _ => None
  }
  let selected_property = match (model.properties, requested_property) {
    (Some(data), Some(id)) =>
      if data.find_project(id) is Some(_) {
        Some(id)
      } else {
        None
      }
    (None, value) => value
    _ => None
  }
  let next = {
    ..model,
    mode,
    water_query,
    selected_water,
    property_query,
    selected_property,
    district,
    min_area: parse_positive(min_area_raw, 100),
    max_total: parse_positive(max_total_raw, 1000),
    evidence: normalize_evidence(evidence_raw),
  }
  let commands : Array[@rabbita.Cmd] = [mode_cmd(mode)]
  match next.properties {
    Some(data) => commands.push(property_filter_cmd(data, next))
    None => ()
  }
  match mode {
    WaterMode => {
      commands.push(@cmd.custom_cmd(fn(_) { glue_clear_property() }))
      match (next.water, selected_water) {
        (Some(data), Some(id)) => {
          commands.push(water_select_effect(data, id, None, false))
          commands.push(panel_cmd("water-detail"))
        }
        _ => {
          commands.push(@cmd.custom_cmd(fn(_) { glue_clear() }))
          commands.push(panel_cmd("water-index"))
        }
      }
    }
    PropertyMode => {
      commands.push(@cmd.custom_cmd(fn(_) { glue_clear() }))
      match selected_property {
        Some(id) => {
          commands.push(property_select_cmd(id))
          commands.push(panel_cmd("property-detail"))
        }
        None => {
          commands.push(@cmd.custom_cmd(fn(_) { glue_clear_property() }))
          commands.push(panel_cmd("property-index"))
        }
      }
    }
    IndustryMode => commands.push(panel_cmd("industry-index"))
    ResaleMode => {
      commands.push(@cmd.custom_cmd(fn(_) { glue_clear() }))
      commands.push(@cmd.custom_cmd(fn(_) { glue_clear_property() }))
      match next.selected_resale {
        Some(id) => {
          commands.push(resale_select_cmd(id))
          commands.push(panel_cmd("resale-detail"))
        }
        None => {
          commands.push(@cmd.custom_cmd(fn(_) { glue_clear_resale() }))
          commands.push(panel_cmd("resale-index"))
        }
      }
    }
  }
  (@cmd.batch(commands), next)
}

///|
fn update(
  emit : @rabbita.Emit[Msg],
  msg : Msg,
  model : Model,
) -> (@rabbita.Cmd, Model) {
  match msg {
    LoadedIndustry(Ok(raw)) => accept_industry(raw, model)
    LoadedIndustry(Err(err)) => {
      println("Industry request failed: " + err.to_string())
      (@rabbita.none, { ..model, industry: None, industry_phase: LoadFailed, })
    }
    RetryIndustry =>
      (load_industry_cmd(emit), { ..model, industry_phase: Loading, })
    FilterIndustry(sector) =>
      industry_update({ ..model, industry_sector: sector, industry_area: "", })
    SelectArea(area) =>
      industry_update({
        ..model,
        industry_area: if area == model.industry_area {
          ""
        } else {
          area
        },
      })
    LoadedWater(Ok(raw)) => accept_water(raw, model)
    LoadedWater(Err(_)) =>
      (@rabbita.none, { ..model, water: None, water_phase: LoadFailed, })
    LoadedProperties(Ok(raw)) => accept_properties(raw, model)
    LoadedProperties(Err(_)) =>
      (
        @rabbita.none,
        { ..model, properties: None, property_phase: LoadFailed, },
      )
    LoadedResale(Ok(raw)) => accept_resale(raw, model)
    LoadedResale(Err(_)) =>
      (@rabbita.none, { ..model, resale: None, resale_phase: LoadFailed, })
    WaterQueryChanged(query) => {
      let next = { ..model, water_query: query, }
      (route_cmd(next, false), next)
    }
    ClearWaterQuery => {
      let next = { ..model, water_query: "", }
      (@cmd.batch([route_cmd(next, false), panel_cmd("water-search")]), next)
    }
    PropertyQueryChanged(query) => {
      let next = { ..model, property_query: query, }
      let commands : Array[@rabbita.Cmd] = [route_cmd(next, false)]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    ClearPropertyQuery => {
      let next = { ..model, property_query: "", }
      let commands : Array[@rabbita.Cmd] = [
        route_cmd(next, false),
        panel_cmd("property-search"),
      ]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    RetryProperties =>
      (
        load_properties_cmd(emit),
        { ..model, properties: None, property_phase: Loading, },
      )
    RetryResale =>
      (load_resale_cmd(emit), { ..model, resale: None, resale_phase: Loading, })
    DistrictChanged(district) => {
      let next = { ..model, district, selected_property: None, }
      let commands : Array[@rabbita.Cmd] = [
        route_cmd(next, false),
        @cmd.custom_cmd(fn(_) { glue_clear_property() }),
      ]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    MinAreaChanged(value) => {
      let next = { ..model, min_area: parse_positive(value, model.min_area), }
      let commands : Array[@rabbita.Cmd] = [route_cmd(next, false)]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    MaxTotalChanged(value) => {
      let next = { ..model, max_total: parse_positive(value, model.max_total), }
      let commands : Array[@rabbita.Cmd] = [route_cmd(next, false)]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    EvidenceChanged(evidence) => {
      let next = { ..model, evidence: normalize_evidence(evidence), }
      let commands : Array[@rabbita.Cmd] = [route_cmd(next, false)]
      match next.properties {
        Some(data) => commands.push(property_filter_cmd(data, next))
        None => ()
      }
      (@cmd.batch(commands), next)
    }
    SwitchMode(value) => {
      let mode = route_mode(value)
      let next = { ..model, mode, }
      let panel = match mode {
        IndustryMode => "industry-index"
        WaterMode =>
          if next.selected_water is Some(_) {
            "water-detail"
          } else {
            "water-index"
          }
        PropertyMode =>
          if next.selected_property is Some(_) {
            "property-detail"
          } else {
            "property-index"
          }
        ResaleMode =>
          if next.selected_resale is Some(_) {
            "resale-detail"
          } else {
            "resale-index"
          }
      }
      (
        @cmd.batch([mode_cmd(mode), route_cmd(next, true), panel_cmd(panel)]),
        next,
      )
    }
    ToggleMoonpet =>
      (@rabbita.none, { ..model, moonpet_open: !model.moonpet_open, })
    MoonpetDraftChanged(value) =>
      (@rabbita.none, { ..model, moonpet_draft: value, })
    MoonpetAsk(input) => {
      let message = input.trim().to_owned()
      if message.is_empty() || model.moonpet_pending {
        (@rabbita.none, model)
      } else {
        let messages = model.moonpet_messages.copy()
        messages.push({ from_user: true, text: message, })
        let next = {
          ..model,
          moonpet_open: true,
          moonpet_draft: "",
          moonpet_pending: true,
          moonpet_error: "",
          moonpet_messages: messages,
        }
        (moonpet_send_cmd(emit, message, moonpet_context(model)), next)
      }
    }
    MoonpetReplied(raw) =>
      match moonpet_reply_result(raw) {
        Ok(reply) => {
          let messages = model.moonpet_messages.copy()
          messages.push({ from_user: false, text: reply, })
          (
            @rabbita.none,
            {
              ..model,
              moonpet_pending: false,
              moonpet_error: "",
              moonpet_messages: messages,
            },
          )
        }
        Err(error) =>
          (
            @rabbita.none,
            { ..model, moonpet_pending: false, moonpet_error: error, },
          )
      }
    RetryWater =>
      (load_water_cmd(emit), { ..model, water: None, water_phase: Loading, })
    ClearWater => {
      let next = { ..model, selected_water: None, }
      (
        @cmd.batch([
          @cmd.custom_cmd(fn(_) { glue_clear() }),
          route_cmd(next, true),
          panel_cmd("water-index"),
        ]),
        next,
      )
    }
    FitWaterChain =>
      match (model.water, model.selected_water) {
        (Some(data), Some(id)) =>
          match chain_bounds(data, upstream_chain(data, id)) {
            Some((a, b, c, d)) =>
              (@cmd.custom_cmd(fn(_) { glue_fit(a, b, c, d) }), model)
            None => (@rabbita.none, model)
          }
        _ => (@rabbita.none, model)
      }
    SelectWater(id, fit) =>
      match model.water {
        Some(data) =>
          match data.entity(id) {
            Some(_) => {
              let next = { ..model, selected_water: Some(id), }
              (
                @cmd.batch([
                  water_select_effect(data, id, None, fit),
                  route_cmd(next, true),
                  panel_cmd("water-detail"),
                ]),
                next,
              )
            }
            None => (@rabbita.none, model)
          }
        None => (@rabbita.none, model)
      }
    MapClicked(lat, lng) =>
      if !(model.mode is WaterMode) {
        (@rabbita.none, model)
      } else {
        match model.water {
          Some(data) =>
            match nearest_water(data, lat, lng) {
              Some((id, slat, slng, _)) => {
                let next = { ..model, selected_water: Some(id), }
                (
                  @cmd.batch([
                    water_select_effect(data, id, Some((slat, slng)), false),
                    route_cmd(next, true),
                    panel_cmd("water-detail"),
                  ]),
                  next,
                )
              }
              None => (@rabbita.none, model)
            }
          None => (@rabbita.none, model)
        }
      }
    SelectProperty(id) =>
      match model.properties {
        Some(data) =>
          match data.find_project(id) {
            Some(_) => {
              let next = { ..model, selected_property: Some(id), }
              (
                @cmd.batch([
                  property_select_cmd(id),
                  route_cmd(next, true),
                  panel_cmd("property-detail"),
                ]),
                next,
              )
            }
            None => (@rabbita.none, model)
          }
        None => (@rabbita.none, model)
      }
    ClearProperty => {
      let next = { ..model, selected_property: None, }
      (
        @cmd.batch([
          @cmd.custom_cmd(fn(_) { glue_clear_property() }),
          route_cmd(next, true),
          panel_cmd("property-index"),
        ]),
        next,
      )
    }
    SelectResale(id) =>
      match model.resale {
        Some(data) =>
          match data.find_community(id) {
            Some(_) => {
              let next = { ..model, selected_resale: Some(id), }
              (
                @cmd.batch([resale_select_cmd(id), panel_cmd("resale-detail")]),
                next,
              )
            }
            None => (@rabbita.none, model)
          }
        None => (@rabbita.none, model)
      }
    ClearResale => {
      let next = { ..model, selected_resale: None, }
      (
        @cmd.batch([
          @cmd.custom_cmd(fn(_) { glue_clear_resale() }),
          panel_cmd("resale-index"),
        ]),
        next,
      )
    }
    RouteChanged(mode, wq, ws, pq, ps, district, min_area, max_total, evidence) =>
      apply_route(
        mode, wq, ws, pq, ps, district, min_area, max_total, evidence, model,
      )
  }
}

///|
fn subscribe(emit : @rabbita.Emit[Msg], _model : Model) -> @sub.Sub {
  let load_sub = @sub.custom_sub(
    "moonprop_init",
    Global,
    InitKey,
    SubLoader(fn(_, scheduler) {
      scheduler.add(
        @cmd.batch([
          load_water_cmd(emit),
          load_properties_cmd(emit),
          load_resale_cmd(emit),
          load_industry_cmd(emit),
        ]),
      )
      atlas.industry_click = Some(fn(area) {
        scheduler.add(emit(SelectArea(area)))
      })
      scheduler.add(@cmd.custom_cmd(fn(_) { glue_init_map("water-map") }))
      Some({
        unload: fn(_) { atlas.industry_click = None },
        update_tagger: fn(_) {  },
      })
    }),
  )
  let click_sub = @sub.custom_sub(
    "watermap_click",
    Global,
    ClickKey,
    SubLoader(fn(_, scheduler) {
      on_map_click(fn(lat, lng) { scheduler.add(emit(MapClicked(lat, lng))) })
      Some({ unload: fn(_) { off_map_click() }, update_tagger: fn(_) {  }, })
    }),
  )
  let property_click_sub = @sub.custom_sub(
    "propertymap_click",
    Global,
    PropertyClickKey,
    SubLoader(fn(_, scheduler) {
      on_property_click(fn(id) { scheduler.add(emit(SelectProperty(id))) })
      Some({
        unload: fn(_) { off_property_click() },
        update_tagger: fn(_) {  },
      })
    }),
  )
  let resale_click_sub = @sub.custom_sub(
    "resalemap_click",
    Global,
    ResaleClickKey,
    SubLoader(fn(_, scheduler) {
      on_resale_click(fn(id) { scheduler.add(emit(SelectResale(id))) })
      Some({ unload: fn(_) { off_resale_click() }, update_tagger: fn(_) {  }, })
    }),
  )
  let route_sub = @sub.custom_sub(
    "moonprop_route",
    Global,
    RouteKey,
    SubLoader(fn(_, scheduler) {
      on_route_change(fn(
        mode,
        wq,
        ws,
        pq,
        ps,
        district,
        min_area,
        max_total,
        evidence,
      ) {
        scheduler.add(
          emit(
            RouteChanged(
              mode, wq, ws, pq, ps, district, min_area, max_total, evidence,
            ),
          ),
        )
      })
      Some({ unload: fn(_) { off_route_change() }, update_tagger: fn(_) {  }, })
    }),
  )
  @sub.batch([
    load_sub, click_sub, property_click_sub, resale_click_sub, route_sub,
  ])
}

///|
fn initial_model() -> Model {
  {
    industry: None,
    trials: [],
    industry_phase: Loading,
    industry_sector: "both",
    industry_area: "",
    water: None,
    properties: None,
    resale: None,
    selected_water: route_selected(glue_route_selected()),
    selected_property: route_selected(glue_route_property_selected()),
    selected_resale: None,
    water_query: glue_route_query(),
    property_query: glue_route_property_query(),
    district: glue_route_district(),
    min_area: parse_positive(glue_route_min_area(), 100),
    max_total: parse_positive(glue_route_max_total(), 1000),
    evidence: normalize_evidence(glue_route_evidence()),
    mode: route_mode(glue_route_mode()),
    water_phase: Loading,
    property_phase: Loading,
    resale_phase: Loading,
    moonpet_open: false,
    moonpet_draft: "",
    moonpet_pending: false,
    moonpet_error: "",
    moonpet_messages: [],
  }
}
