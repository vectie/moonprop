///| Leaflet rendering, property-marker, route, and interaction bridges.

///|
pub extern "js" fn glue_init_map(el : String) -> Unit = "(el) => { if (window.WaterGlue) window.WaterGlue.init(el); }"

///|
pub extern "js" fn glue_set_data(raw : String) -> Unit = "(raw) => { if (window.WaterGlue) window.WaterGlue.setData(raw); }"

///|
pub extern "js" fn glue_set_property_data(raw : String) -> Unit = "(raw) => { if (window.WaterGlue) window.WaterGlue.setPropertyData(raw); }"

///|
pub extern "js" fn glue_set_resale_data(raw : String) -> Unit = "(raw) => { if (window.WaterGlue) window.WaterGlue.setResaleData(raw); }"

///|
pub extern "js" fn glue_set_mode(mode : String) -> Unit = "(mode) => { if (window.WaterGlue) window.WaterGlue.setMode(mode); }"

///|
pub extern "js" fn glue_filter_properties(ids_json : String) -> Unit = "(ids) => { if (window.WaterGlue) window.WaterGlue.filterProperties(ids); }"

///|
pub extern "js" fn glue_select_property(id : String) -> Unit = "(id) => { if (window.WaterGlue) window.WaterGlue.selectProperty(id); }"

///|
pub extern "js" fn glue_clear_property() -> Unit = "() => { if (window.WaterGlue) window.WaterGlue.clearProperty(); }"

///|
pub extern "js" fn glue_select_resale(id : String) -> Unit = "(id) => { if (window.WaterGlue) window.WaterGlue.selectResale(id); }"

///|
pub extern "js" fn glue_clear_resale() -> Unit = "() => { if (window.WaterGlue) window.WaterGlue.clearResale(); }"

///|
pub extern "js" fn glue_select(
  sel : String,
  chain_json : String,
  snap_lat : Double,
  snap_lng : Double,
  has_snap : Bool,
) -> Unit = "(sel, cj, la, ln, hs) => { if (window.WaterGlue) window.WaterGlue.select(sel, cj, la, ln, hs); }"

///|
pub extern "js" fn glue_clear() -> Unit = "() => { if (window.WaterGlue) window.WaterGlue.clear(); }"

///|
pub extern "js" fn glue_fit(
  min_lat : Double,
  min_lng : Double,
  max_lat : Double,
  max_lng : Double,
) -> Unit = "(a, b, c, d) => { if (window.WaterGlue) window.WaterGlue.fit(a, b, c, d); }"

///|
pub extern "js" fn glue_route_query() -> String = "() => window.WaterGlue ? window.WaterGlue.routeQuery() : ''"

///|
pub extern "js" fn glue_route_selected() -> String = "() => window.WaterGlue ? window.WaterGlue.routeSelected() : ''"

///|
pub extern "js" fn glue_route_mode() -> String = "() => window.WaterGlue ? window.WaterGlue.routeMode() : 'water'"

///|
pub extern "js" fn glue_route_property_query() -> String = "() => window.WaterGlue ? window.WaterGlue.routePropertyQuery() : ''"

///|
pub extern "js" fn glue_route_property_selected() -> String = "() => window.WaterGlue ? window.WaterGlue.routePropertySelected() : ''"

///|
pub extern "js" fn glue_route_district() -> String = "() => window.WaterGlue ? window.WaterGlue.routeDistrict() : ''"

///|
pub extern "js" fn glue_route_min_area() -> String = "() => window.WaterGlue ? window.WaterGlue.routeMinArea() : '100'"

///|
pub extern "js" fn glue_route_max_total() -> String = "() => window.WaterGlue ? window.WaterGlue.routeMaxTotal() : '1000'"

///|
pub extern "js" fn glue_route_evidence() -> String = "() => window.WaterGlue ? window.WaterGlue.routeEvidence() : 'all'"

///|
pub extern "js" fn glue_update_route(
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
) -> Unit = "(m, wq, ws, pq, ps, d, a, t, e, p) => { if (window.WaterGlue) window.WaterGlue.updateRoute(m, wq, ws, pq, ps, d, a, t, e, p); }"

///|
pub extern "js" fn glue_panel_transition(mode : String) -> Unit = "(mode) => { if (window.WaterGlue) window.WaterGlue.panelTransition(mode); }"

///|
extern "js" fn register_click_bridge(f : (Double, Double) -> Unit) -> Unit = "(f) => { window.__wm_click = function(lat, lng) { f(lat, lng); }; }"

///|
extern "js" fn unregister_click_bridge() -> Unit = "() => { window.__wm_click = null; }"

///|
pub fn on_map_click(f : (Double, Double) -> Unit) -> Unit {
  register_click_bridge(f)
}

///|
pub fn off_map_click() -> Unit {
  unregister_click_bridge()
}

///|
extern "js" fn register_property_click_bridge(f : (String) -> Unit) -> Unit = "(f) => { window.__wm_property_click = function(id) { f(id); }; }"

///|
extern "js" fn unregister_property_click_bridge() -> Unit = "() => { window.__wm_property_click = null; }"

///|
pub fn on_property_click(f : (String) -> Unit) -> Unit {
  register_property_click_bridge(f)
}

///|
pub fn off_property_click() -> Unit {
  unregister_property_click_bridge()
}

///|
extern "js" fn register_resale_click_bridge(f : (String) -> Unit) -> Unit = "(f) => { window.__wm_resale_click = function(id) { f(id); }; }"

///|
extern "js" fn unregister_resale_click_bridge() -> Unit = "() => { window.__wm_resale_click = null; }"

///|
pub fn on_resale_click(f : (String) -> Unit) -> Unit {
  register_resale_click_bridge(f)
}

///|
pub fn off_resale_click() -> Unit {
  unregister_resale_click_bridge()
}

///|
extern "js" fn register_route_bridge(
  f : (String, String, String, String, String, String, String, String, String) -> Unit,
) -> Unit = "(f) => { window.__wm_route = function(m, wq, ws, pq, ps, d, a, t, e) { f(m, wq, ws, pq, ps, d, a, t, e); }; }"

///|
extern "js" fn unregister_route_bridge() -> Unit = "() => { window.__wm_route = null; }"

///|
pub fn on_route_change(
  f : (String, String, String, String, String, String, String, String, String) -> Unit,
) -> Unit {
  register_route_bridge(f)
}

///|
pub fn off_route_change() -> Unit {
  unregister_route_bridge()
}
