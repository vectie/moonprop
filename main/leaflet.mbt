///|
fn leaflet(name : String, args : FixedArray[@js.Value]) -> @js.Value {
  call(global("L"), name, args)
}

///|
fn attach(layer : @js.Value, target : @js.Value) -> Unit {
  invoke(layer, "addTo", [target])
}

///|
fn group(name : String) -> @js.Value {
  atlas.groups[name]
}

///|
fn set_layer(parent : @js.Value, layer : @js.Value, show : Bool) -> Unit {
  let present : Bool = call(parent, "hasLayer", [layer]).cast()
  if show != present {
    invoke(parent, if show { "addLayer" } else { "removeLayer" }, [layer])
  }
}

///|
fn map_zoom() -> Double {
  call(atlas.map, "getZoom", []).cast()
}

///|
fn map_crs() -> @js.Value {
  let projection = options({})
  projection.set_with_string(
    "bounds",
    leaflet("bounds", [
      options([-20037726.37, -12474104.17]),
      options([20037726.37, 12474104.17]),
    ]),
  )
  projection.set_with_string("project", (p : @js.Value) => {
    let mc = @geodesy.wgs_to_baidu({
      lat: p.get_with_string("lat"),
      lng: p.get_with_string("lng"),
    })
    leaflet("point", [web(mc.lng), web(mc.lat)])
  })
  projection.set_with_string("unproject", (p : @js.Value) => {
    let wgs = @geodesy.baidu_to_wgs({
      lat: p.get_with_string("y"),
      lng: p.get_with_string("x"),
    })
    leaflet("latLng", [web(wgs.lat), web(wgs.lng)])
  })
  let crs = leaflet("extend", [
    options({}),
    prop(prop(global("L"), "CRS"), "Earth"),
  ])
  let transform : @js.Value = global("L").new_with_string("Transformation", [
    1, 0, -1, 0,
  ])
  crs.set_with_string("code", "BD:09-WGS84-BRIDGE")
  crs.set_with_string("projection", projection)
  crs.set_with_string("transformation", transform)
  crs.set_with_string("infinite", true)
  crs.set_with_string("scale", (z : Double) => @math.pow(2, z - 18))
  crs.set_with_string("zoom", (scale : Double) => @math.log2(scale) + 18)
  crs
}

///|
fn base_tiles(container : @js.Value) -> Unit {
  let url = "https://maponline{s}.bdimg.com/tile/?qt=vtile&x={x}&y={y}&z={z}&styles=pl&scaler=1&udt=20260809"
  let config = options({
    "subdomains": "0123",
    "minZoom": 3,
    "maxZoom": 18,
    "noWrap": true,
    "opacity": 1,
    "className": "baidu-normal-tiles",
    "attribution": "© Baidu - GS(2025)4125号",
  })
  let tiles = leaflet("tileLayer", [web(url), config])
  tiles.set_with_string("getTileUrl", (coords : @js.Value) => {
    let args = options({})
    args.set_with_string("s", call(tiles, "_getSubdomain", [coords]))
    args.set_with_string("x", prop(coords, "x"))
    args.set_with_string("y", @geodesy.baidu_row(coords.get_with_string("y")))
    args.set_with_string("z", call(tiles, "_getZoomForUrl", []))
    call(prop(global("L"), "Util"), "template", [web(url), args])
  })
  let warning = call(global("document"), "createElement", [web("div")])
  warning.set_with_string("className", "tile-warning")
  invoke(warning, "setAttribute", [web("role"), web("status")])
  warning.set_with_string(
    "textContent", "底图服务暂时不可用，仍可查阅图层资料。",
  )
  invoke(container, "appendChild", [warning])
  invoke(tiles, "on", [
    web("tileerror"),
    web(() => css_toggle(warning, "is-visible", true)),
  ])
  invoke(tiles, "on", [
    web("tileload"),
    web(() => css_toggle(warning, "is-visible", false)),
  ])
  attach(tiles, atlas.map)
}

///|
fn setup_map(container : @js.Value) -> Unit {
  let config = options({
    "center": [39.905, 116.42],
    "zoom": 11,
    "minZoom": 10,
    "maxZoom": 16,
    "zoomControl": false,
    "attributionControl": true,
    "preferCanvas": true,
    "fadeAnimation": false,
  })
  config.set_with_string("crs", map_crs())
  let map = leaflet("map", [container, config])
  atlas.map = map
  let attribution = prop(map, "attributionControl")
  invoke(attribution, "setPrefix", [web(false)])
  invoke(attribution, "addAttribution", [
    web(
      "水系几何: OSM | 新房: 百度地图 POI | 二手小区: Google/OSM/板块近似定位线索 | 底图: © 2026 Baidu",
    ),
  ])
  attach(
    call(prop(global("L"), "control"), "zoom", [
      options({ "position": "bottomright" }),
    ]),
    map,
  )
  base_tiles(container)
  let panes = [
    ("ringPane", 399),
    ("waterPane", 410),
    ("arrowPane", 430),
    ("markPane", 450),
    ("hlPane", 460),
    ("snapPane", 470),
    ("propertyGlassPane", 485),
    ("propertyPane", 490),
    ("resalePane", 495),
  ]
  for pane in panes {
    let el = call(map, "createPane", [web(pane.0)])
    prop(el, "style").set_with_string("zIndex", pane.1.to_string())
  }
  for
    name in [
      "covers", "projects", "resale", "base", "labels", "arrows", "sources", "recharges",
      "highlight", "snap", "industry",
    ] {
    let layer = leaflet("layerGroup", [])
    atlas.groups[name] = layer
    if name != "labels" {
      attach(layer, map)
    }
  }
  if atlas.water is Some(data) {
    build_water(data)
  }
  if atlas.properties is Some(data) {
    build_properties(data)
  }
  if atlas.resale is Some(data) {
    build_resale(data)
  }
  glue_set_mode(glue_route_mode())
  invoke(map, "on", [
    web("click"),
    web((e : @js.Value) => {
      if atlas.mode == "water" && atlas.water_click is Some(send) {
        let point = prop(e, "latlng")
        send(point.get_with_string("lat"), point.get_with_string("lng"))
      }
    }),
  ])
  invoke(map, "on", [
    web("zoomend"),
    web(() => {
      let z = map_zoom()
      css_toggle(container, "z12", z >= 12)
      set_layer(map, group("labels"), z >= 12)
      if atlas.water is Some(data) {
        refresh_arrows(data, z)
      }
    }),
  ])
  later(80, () => invoke(map, "invalidateSize", []))
  if defined(global("ResizeObserver")) {
    let observer : @js.Value = @js.globalThis.new_with_string(
      "ResizeObserver",
      [web(() => invoke(map, "invalidateSize", [options({ "pan": false })]))],
    )
    invoke(observer, "observe", [container])
  }
}

///|
pub fn glue_init_map(el : String) -> Unit {
  if !defined(global("document")) || defined(atlas.map) {
    return
  }
  fn ready(tries : Int32) -> Unit {
    let container = element(el)
    if defined(container) {
      setup_map(container)
    } else if tries < 200 {
      later(50, () => ready(tries + 1))
    }
  }
  ready(0)
}

///|
pub fn glue_fit(
  min_lat : Double,
  min_lng : Double,
  max_lat : Double,
  max_lng : Double,
) -> Unit {
  if !defined(atlas.map) {
    return
  }
  let bounds = leaflet("latLngBounds", [
    options([min_lat, min_lng]),
    options([max_lat, max_lng]),
  ])
  let reduce = reduced_motion()
  let duration = if reduce { 0.0 } else { 0.9 }
  invoke(atlas.map, "flyToBounds", [
    call(bounds, "pad", [web(0.12)]),
    options({ "maxZoom": 12, "duration": duration, "animate": !reduce }),
  ])
}

///|
fn escape_html(s : String) -> String {
  s
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
  .replace_all(old="'", new="&#39;")
}

///|
fn pin(point : Array[Double], icon : Json, style : Json) -> @js.Value {
  let config = options(style)
  config.set_with_string("icon", leaflet("divIcon", [options(icon)]))
  leaflet("marker", [options(Json(point)), config])
}
