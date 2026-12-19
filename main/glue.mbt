///|
/// One app owns one map. Layer groups are created after the DOM is mounted.
/// Data and selection callbacks can arrive before that point.
priv struct MapView {
  mut industry_model : Model?
  mut industry_click : ((String) -> Unit)?
  mut map : @js.Value
  mut water : WaterData?
  mut properties : PropertyData?
  mut resale : ResaleData?
  mut mode : String
  mut selected : String
  mut chain : Array[String]
  mut snap : Array[Double]?
  mut project : String
  mut community : String
  mut visible : Set[String]?
  groups : Map[String, @js.Value]
  project_pins : Map[String, @js.Value]
  covers : Map[String, @js.Value]
  resale_pins : Map[String, @js.Value]
  lines : Map[String, Array[@js.Value]]
  lakes : Map[String, Array[@js.Value]]
  paths : Map[String, Array[Array[Array[Double]]]]
  mut water_click : ((Double, Double) -> Unit)?
  mut property_click : ((String) -> Unit)?
  mut resale_click : ((String) -> Unit)?
  mut route : ((
    String,
    String,
    String,
    String,
    String,
    String,
    String,
    String,
    String,
  ) -> Unit)?
  mut listening : Bool
}

///|
let atlas : MapView = {
  map: global("undefined"),
  water: None,
  properties: None,
  resale: None,
  industry_model: None,
  industry_click: None,
  mode: "water",
  selected: "",
  chain: [],
  snap: None,
  project: "",
  community: "",
  visible: None,
  groups: Map([]),
  project_pins: Map([]),
  covers: Map([]),
  resale_pins: Map([]),
  lines: Map([]),
  lakes: Map([]),
  paths: Map([]),
  water_click: None,
  property_click: None,
  resale_click: None,
  route: None,
  listening: false,
}

///|
fn load_water_map(data : WaterData) -> Unit {
  atlas.water = Some(data)
  atlas.paths.clear()
  if defined(atlas.map) {
    build_water(data)
  }
}

///|
fn load_property_map(data : PropertyData) -> Unit {
  atlas.properties = Some(data)
  if defined(atlas.map) {
    build_properties(data)
  }
}

///|
fn load_resale_map(data : ResaleData) -> Unit {
  atlas.resale = Some(data)
  if defined(atlas.map) {
    build_resale(data)
  }
}

///|
pub fn glue_set_data(raw : String) -> Unit {
  if decode_water_data(raw) is Some(data) {
    load_water_map(data)
  }
}

///|
pub fn glue_set_property_data(raw : String) -> Unit {
  if decode_property_data(raw) is Some(data) {
    load_property_map(data)
  }
}

///|
pub fn glue_set_resale_data(raw : String) -> Unit {
  if decode_resale_data(raw) is Some(data) {
    load_resale_map(data)
  }
}

///|
pub fn on_map_click(f : (Double, Double) -> Unit) -> Unit {
  atlas.water_click = Some(f)
}

///|
pub fn off_map_click() -> Unit {
  atlas.water_click = None
}

///|
pub fn on_property_click(f : (String) -> Unit) -> Unit {
  atlas.property_click = Some(f)
}

///|
pub fn off_property_click() -> Unit {
  atlas.property_click = None
}

///|
pub fn on_resale_click(f : (String) -> Unit) -> Unit {
  atlas.resale_click = Some(f)
}

///|
pub fn off_resale_click() -> Unit {
  atlas.resale_click = None
}

///|
pub fn on_route_change(
  f : (String, String, String, String, String, String, String, String, String) -> Unit,
) -> Unit {
  atlas.route = Some(f)
  if !atlas.listening && defined(global("window")) {
    atlas.listening = true
    event(global("window"), "popstate", _ => {
      if atlas.route is Some(send) {
        send(
          glue_route_mode(),
          glue_route_query(),
          glue_route_selected(),
          glue_route_property_query(),
          glue_route_property_selected(),
          glue_route_district(),
          glue_route_min_area(),
          glue_route_max_total(),
          glue_route_evidence(),
        )
      }
    })
  }
}

///|
pub fn off_route_change() -> Unit {
  atlas.route = None
}

///|
fn current_url() -> @js.Value {
  @js.globalThis.new_with_string("URL", [prop(global("location"), "href")])
}

///|
fn parameter(key : String, fallback~ : String = "") -> String {
  if !defined(global("location")) {
    return fallback
  }
  let value = call(prop(current_url(), "searchParams"), "get", [web(key)])
  if value.is_string() && !value.to_string().is_empty() {
    value.cast()
  } else {
    fallback
  }
}

///|
fn valid_mode(mode : String) -> String {
  if mode is ("property" | "resale" | "industry") {
    mode
  } else {
    "water"
  }
}

///|
pub fn glue_route_mode() -> String {
  valid_mode(parameter("mode"))
}

///|
pub fn glue_route_query() -> String {
  parameter("q")
}

///|
pub fn glue_route_selected() -> String {
  parameter("water")
}

///|
pub fn glue_route_property_query() -> String {
  parameter("pq")
}

///|
pub fn glue_route_property_selected() -> String {
  parameter("property")
}

///|
pub fn glue_route_district() -> String {
  parameter("district")
}

///|
pub fn glue_route_min_area() -> String {
  parameter("min_area", fallback="100")
}

///|
pub fn glue_route_max_total() -> String {
  parameter("max_total", fallback="1000")
}

///|
pub fn glue_route_evidence() -> String {
  parameter("evidence", fallback="all")
}

///|
pub fn glue_update_route(
  mode : String,
  water_query : String,
  water_selected : String,
  property_query : String,
  property_selected : String,
  district : String,
  min_area : String,
  max_total : String,
  evidence : String,
  push : Bool,
) -> Unit {
  if !defined(global("location")) {
    return
  }
  let url = current_url()
  let params = prop(url, "searchParams")
  let fields = [
    ("mode", valid_mode(mode), "water"),
    ("q", water_query, ""),
    ("water", water_selected, ""),
    ("pq", property_query, ""),
    ("property", property_selected, ""),
    ("district", district, ""),
    ("min_area", min_area, "100"),
    ("max_total", max_total, "1000"),
    ("evidence", evidence, "all"),
  ]
  for item in fields {
    let (name, value, default) = item
    if value.is_empty() || value == default {
      invoke(params, "delete", [web(name)])
    } else {
      invoke(params, "set", [web(name), web(value)])
    }
  }
  let next = prop(url, "pathname").to_string() +
    prop(url, "search").to_string() +
    prop(url, "hash").to_string()
  invoke(global("history"), if push { "pushState" } else { "replaceState" }, [
    options({}),
    web(""),
    web(next),
  ])
}

///|
pub fn glue_panel_transition(mode : String) -> Unit {
  if !defined(global("requestAnimationFrame")) {
    return
  }
  invoke(@js.globalThis, "requestAnimationFrame", [
    web(() => {
      let panel = call(global("document"), "querySelector", [web(".side-body")])
      if defined(panel) {
        invoke(panel, "scrollTo", [options({ "top": 0, "behavior": "auto" })])
      }
      invoke(@js.globalThis, "requestAnimationFrame", [
        web(() => {
          let target = match mode {
            "water-detail" => element("detail-title")
            "property-detail" => element("property-detail-title")
            "resale-detail" => element("resale-detail-title")
            "water-search" | "property-search" => element(mode)
            _ => global("undefined")
          }
          if defined(target) {
            invoke(target, "focus", [
              options({ "preventScroll": mode.has_suffix("-detail") }),
            ])
          }
          if defined(atlas.map) {
            invoke(atlas.map, "invalidateSize", [options({ "pan": false })])
          }
        }),
      ])
    }),
  ])
}
