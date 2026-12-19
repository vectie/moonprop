///|
priv struct Launch {
  key : String
  label : String
  stroke : String
  fill : String
}

///|
fn launch_info(claim : String, status : String, captured : String) -> Launch {
  let year_pattern = @js.globalThis.new_with_string("RegExp", [
    web("(?:^|\\D)(20\\d{2})(?:\\D|$)"),
  ])
  let month_pattern = @js.globalThis.new_with_string("RegExp", [
    web("^(20\\d{2})-(0[1-9]|1[0-2])"),
  ])
  let year_match = call(year_pattern, "exec", [web(claim)])
  let year : String = if defined(year_match) {
    year_match.get_with_index(1)
  } else {
    ""
  }
  let month = call(month_pattern, "exec", [web(claim)])
  let snapshot = call(web(captured), "slice", [web(0), web(7)]).to_string()
  let future = defined(month) &&
    !snapshot.is_empty() &&
    (month.get_with_index(0) : String) > snapshot
  if future ||
    ["尚未开盘", "未开盘", "待开盘", "即将开盘"]
    .iter()
    .any(tag => status.contains(tag)) {
    return {
      key: "not-opened",
      label: "尚未开盘",
      stroke: "#FF8DB8",
      fill: "#F03E7A",
    }
  }
  let (stroke, fill) = match year {
    "2024" => ("#62F5D8", "#00BFA6")
    "2025" => ("#8DCCFF", "#168BE8")
    "2026" => ("#D8B4FF", "#9B5DE5")
    _ => ("#D0D7DE", "#7D8893")
  }
  if year.is_empty() {
    { key: "other", label: "开盘年份待核", stroke, fill, }
  } else {
    { key: year, label: year + "年开盘", stroke, fill, }
  }
}

///|
fn resale_color(year : Int32) -> String {
  if year <= 2016 {
    "#d97706"
  } else if year <= 2018 {
    "#ea580c"
  } else if year <= 2020 {
    "#c026d3"
  } else if year <= 2021 {
    "#7c3aed"
  } else if year <= 2022 {
    "#2563eb"
  } else {
    "#0891b2"
  }
}

///|
fn on_pin(layer : @js.Value, id : String, resale : Bool) -> Unit {
  invoke(layer, "on", [
    web("click"),
    web((e : @js.Value) => {
      let original = prop(e, "originalEvent")
      if defined(original) {
        invoke(prop(global("L"), "DomEvent"), "stopPropagation", [original])
      }
      let listener = if resale {
        atlas.resale_click
      } else {
        atlas.property_click
      }
      if listener is Some(send) {
        send(id)
      }
    }),
  ])
}

///|
fn pin_selection(markers : Map[String, @js.Value], selected : String) -> Unit {
  for id, layer in markers {
    let el = call(layer, "getElement", [])
    if defined(el) {
      css_toggle(el, "is-selected", id == selected)
    }
  }
}

///|
fn project_selection() -> Unit {
  pin_selection(atlas.project_pins, atlas.project)
  for id, cover in atlas.covers {
    let active = id == atlas.project
    let style : Json = if active {
      { "weight": 4, "fillOpacity": 0.58, "opacity": 1 }
    } else {
      { "weight": 2, "fillOpacity": 0.34, "opacity": 0.92 }
    }
    invoke(cover, "setStyle", [options(style)])
    if active {
      invoke(cover, "bringToFront", [])
    }
  }
}

///|
fn show_projects() -> Unit {
  if !defined(atlas.map) {
    return
  }
  for id, marker in atlas.project_pins {
    let visible = match atlas.visible {
      None => true
      Some(ids) => ids.contains(id)
    }
    set_layer(group("covers"), atlas.covers[id], visible)
    set_layer(group("projects"), marker, visible)
  }
  project_selection()
}

///|
fn build_properties(data : PropertyData) -> Unit {
  for name in ["projects", "covers"] {
    invoke(group(name), "clearLayers", [])
  }
  atlas.project_pins.clear()
  atlas.covers.clear()
  for p in data.projects {
    if p.location.length() != 2 {
      continue
    }
    let status = match p.verification_status {
      "partially-verified" | "conflicted" => p.verification_status
      _ => "unverified"
    }
    let launch = launch_info(
      p.claimed_launch,
      p.claimed_status,
      data.captured_at,
    )
    let name = if p.display_name.is_empty() { p.name } else { p.display_name }
    let cover = leaflet("circle", [
      options(Json(p.location)),
      options({
        "radius": p.cover_radius_m,
        "color": launch.stroke,
        "weight": 2,
        "opacity": 0.92,
        "fillColor": launch.fill,
        "fillOpacity": 0.34,
        "className": "property-glass property-glass-launch-" + launch.key,
        "pane": "propertyGlassPane",
        "interactive": true,
      }),
    ])
    invoke(cover, "bindTooltip", [
      web(escape_html(launch.label + " · " + name)),
      options({ "direction": "center", "className": "property-glass-tooltip" }),
    ])
    on_pin(cover, p.id, false)
    let html =
      $|<div class="property-pin property-pin-\{status} property-pin-launch-\{launch.key}" data-property-id="\{escape_html(p.id)}"><span class="property-pin-dot"></span><span class="property-pin-label"><b>\{escape_html(launch.label)}</b> · \{escape_html(name)}</span></div>
    let alt = launch.label + "；" + name
    let marker = pin(
      p.location,
      {
        "className": "property-pin-wrap",
        "html": html,
        "iconSize": [150, 30],
        "iconAnchor": [15, 15],
      },
      {
        "interactive": true,
        "keyboard": true,
        "title": alt + "（百度POI定位；彩色范围为视觉示意）",
        "alt": alt,
        "pane": "propertyPane",
        "riseOnHover": true,
      },
    )
    on_pin(marker, p.id, false)
    atlas.covers[p.id] = cover
    atlas.project_pins[p.id] = marker
  }
  show_projects()
  if atlas.mode == "property" {
    focus_pin(false, false)
  }
}

///|
fn build_resale(data : ResaleData) -> Unit {
  invoke(group("resale"), "clearLayers", [])
  atlas.resale_pins.clear()
  for p in data.communities {
    if p.location.length() != 2 {
      continue
    }
    let years = p.qualifying_completion_years
    let first = years.get(0).unwrap_or(2016)
    let label = years.map(y => y.to_string()).join("/")
    let mixed = !p.excluded_completion_years.is_empty()
    let extra = if mixed { " is-mixed" } else { "" }
    let note = if mixed { " · 仅部分符合" } else { "" }
    let html =
      $|<div class="resale-pin\{extra}" style="--resale-color:\{resale_color(first)}" data-resale-id="\{escape_html(p.id)}"><span class="resale-pin-dot"><b>\{first}</b></span><span class="resale-pin-label"><b>\{label}年</b> · \{escape_html(p.name)}\{note}</span></div>
    let title = label +
      "年竣工部分；" +
      p.name +
      (if mixed { "；更早年份部分已排除" } else { "" })
    let marker = pin(
      p.location,
      {
        "className": "resale-pin-wrap",
        "html": html,
        "iconSize": [174, 34],
        "iconAnchor": [17, 17],
      },
      {
        "interactive": true,
        "keyboard": true,
        "title": title,
        "alt": p.name + "，合格竣工年" + label,
        "pane": "resalePane",
        "riseOnHover": true,
      },
    )
    on_pin(marker, p.id, true)
    atlas.resale_pins[p.id] = marker
    attach(marker, group("resale"))
  }
  pin_selection(atlas.resale_pins, atlas.community)
  if atlas.mode == "resale" {
    focus_pin(true, false)
  }
}

///|
fn location_for(resale : Bool) -> Array[Double]? {
  if resale {
    atlas.resale
    .bind(data => data.find_community(atlas.community))
    .map(p => p.location)
  } else {
    atlas.properties
    .bind(data => data.find_project(atlas.project))
    .map(p => p.location)
  }
}

///|
fn focus_pin(resale : Bool, animate : Bool) -> Unit {
  guard defined(atlas.map) &&
    location_for(resale) is Some(location) &&
    location.length() == 2 else {
    return
  }
  if resale {
    pin_selection(atlas.resale_pins, atlas.community)
  } else {
    if atlas.project_pins.get(atlas.project) is Some(pin) {
      set_layer(group("projects"), pin, true)
      set_layer(group("covers"), atlas.covers[atlas.project], true)
    }
    project_selection()
  }
  let zoom = map_zoom().max(if resale { 14 } else { 15 })
  if animate && !reduced_motion() {
    invoke(atlas.map, "flyTo", [
      options(Json(location)),
      web(zoom),
      options({ "animate": true, "duration": 0.65 }),
    ])
  } else {
    invoke(atlas.map, "setView", [
      options(Json(location)),
      web(zoom),
      options({ "animate": false }),
    ])
  }
}

///|
pub fn glue_set_mode(mode : String) -> Unit {
  atlas.mode = valid_mode(mode)
  if !defined(atlas.map) {
    return
  }
  let container = call(atlas.map, "getContainer", [])
  css_toggle(container, "mode-property", atlas.mode == "property")
  css_toggle(container, "mode-resale", atlas.mode == "resale")
  css_toggle(container, "mode-industry", atlas.mode == "industry")
  draw_industry()
  if atlas.mode == "industry" {
    return
  }
  let (center, zoom) = match atlas.mode {
    "property" =>
      match location_for(false) {
        Some(loc) => (loc, 15)
        None => ([39.96, 116.40], 10)
      }
    "resale" =>
      match location_for(true) {
        Some(loc) => (loc, 14)
        None => ([40.0, 116.43], 10)
      }
    _ => ([39.905, 116.42], 11)
  }
  invoke(atlas.map, "setView", [
    options(Json(center)),
    web(zoom),
    options({ "animate": false }),
  ])
}

///|
pub fn glue_filter_properties(ids_json : String) -> Unit {
  let values = @json.parse(ids_json) catch { _ => @json.null }
  let ids : Set[String] = Set([])
  if values is Array(items) {
    for item in items {
      if item is String(id) {
        ids.insert(id)
      }
    }
  }
  atlas.visible = Some(ids)
  show_projects()
}

///|
pub fn glue_select_property(id : String) -> Unit {
  atlas.project = id
  focus_pin(false, true)
}

///|
pub fn glue_clear_property() -> Unit {
  atlas.project = ""
  project_selection()
}

///|
pub fn glue_select_resale(id : String) -> Unit {
  atlas.community = id
  focus_pin(true, true)
}

///|
pub fn glue_clear_resale() -> Unit {
  atlas.community = ""
  pin_selection(atlas.resale_pins, "")
}
