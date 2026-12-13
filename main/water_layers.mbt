///|
let major_labels : Set[String] = Set([
  "wenyu", "beiyun", "qinghe", "bahe", "tonghui", "liangshui", "jingmi", "kunyu",
  "yongdingyin", "nanchang", "nanhaocheng", "beihaocheng", "xiaotaihou", "lianhua",
  "renminqu",
])

///|
let arrow_major : Set[String] = Set([
  "wenyu", "beiyun", "qinghe", "bahe", "tonghui", "liangshui", "jingmi", "kunyu",
  "yongdingyin", "xinfeng", "xiaotaihou", "lianhua",
])

///|
fn river_color(value : String) -> String {
  if value.length() == 7 &&
    value.has_prefix("#") &&
    value[1:].iter().all(ch => ch is ('0'..<='9' | 'a'..<='f' | 'A'..<='F')) {
    value
  } else {
    "#2E6C9C"
  }
}

///|
fn category(data : WaterData, name : String) -> CatInfo {
  data.categories
  .get(name)
  .unwrap_or({ label: "", color: "#2E6C9C", weight: 3, dash: "", })
}

///|
fn oriented_paths(
  data : WaterData,
  river : WaterSystem,
) -> Array[Array[Array[Double]]] {
  if atlas.paths.get(river.id) is Some(paths) {
    return paths
  }
  let downstream : Array[Array[Double]] = []
  for next in data.systems {
    if next.inflows.contains(river.id) {
      for path in next.paths {
        for p in path {
          downstream.push(p)
        }
      }
    }
  }
  fn nearest(p : Array[Double]) -> Double {
    let mut distance = 1.0e18
    for q in downstream {
      let x = (q[1] - p[1]) * 0.79
      let y = q[0] - p[0]
      distance = distance.min(x * x + y * y)
    }
    distance
  }
  let result = river.paths.map(path => {
    if path.length() < 2 {
      return path
    }
    let a = path[0]
    let b = path[path.length() - 1]
    let reverse = if downstream.is_empty() {
      a[0] < b[0]
    } else {
      nearest(a) < nearest(b)
    }
    if reverse {
      [
        for i in 0..<path.length() => path[path.length() - i - 1]
      ]
    } else {
      path
    }
  })
  atlas.paths[river.id] = result
  result
}

///|
fn flow_arrows(
  paths : Array[Array[Array[Double]]],
  step : Double,
  emit : (Array[Double], Double) -> Unit,
) -> Unit {
  for path in paths {
    let mut offset = step * 0.6
    for i in 1..<path.length() {
      let a = path[i - 1]
      let b = path[i]
      let lat = b[0] - a[0]
      let lng = b[1] - a[1]
      let length = @math.hypot(lat * 111, lng * 88)
      if length < 1.0e-6 {
        continue
      }
      while offset <= length {
        let fraction = offset / length
        emit(
          [a[0] + lat * fraction, a[1] + lng * fraction],
          @math.atan2(lng * 88, lat * 111) * 180 / 3.141592653589793,
        )
        offset += step
      }
      offset -= length
    }
  }
}

///|
fn draw_arrows(
  data : WaterData,
  river : WaterSystem,
  step : Double,
  active : Bool,
) -> Unit {
  let color = if active {
    "#0033CC"
  } else {
    river_color(category(data, river.cat).color)
  }
  let opacity = if active { "1" } else { "0.85" }
  let pane = if active { "hlPane" } else { "arrowPane" }
  let layer = group(if active { "highlight" } else { "arrows" })
  let size = if active { 18 } else { 16 }
  flow_arrows(oriented_paths(data, river), step, (point, angle) => {
    let html =
      $|<svg width="\{size}" height="\{size}" viewBox="0 0 16 16" style="transform:rotate(\{angle}deg)"><path d="M8 2 L13 13 L8 10 L3 13 Z" fill="\{color}" fill-opacity="\{opacity}"/></svg>
    let marker = pin(
      point,
      {
        "className": "flow-arrow",
        "html": html,
        "iconSize": [size, size],
        "iconAnchor": [size / 2, size / 2],
      },
      { "interactive": false, "pane": pane, "keyboard": false },
    )
    attach(marker, layer)
    if !active && !atlas.selected.is_empty() {
      invoke(marker, "setOpacity", [web(0.12)])
    }
  })
}

///|
fn refresh_arrows(data : WaterData, zoom : Double) -> Unit {
  invoke(group("arrows"), "clearLayers", [])
  for river in data.systems {
    if river.km < 1.2 ||
      river.cat == "ext" ||
      (zoom < 12 && !arrow_major.contains(river.id)) {
      continue
    }
    let step = if river.km > 20 {
      4.5
    } else if river.km > 8 {
      3.2
    } else {
      2.2
    }
    draw_arrows(data, river, step, false)
  }
}

///|
fn draw_marks(data : WaterData) -> Unit {
  let seen : Set[(Bool, String, String)] = Set([])
  fn draw(id : String, marks : Array[Mark], source : Bool) {
    for mark in marks {
      if mark.loc.length() < 2 {
        continue
      }
      let key = (source, mark.name, Json(mark.loc).stringify())
      if seen.contains(key) {
        continue
      }
      seen.insert(key)
      let eid = escape_html(id)
      let icon : Json = if source {
        let suffix = if mark.virt {
          "（境外示意）"
        } else if mark.external {
          "（六环外）"
        } else {
          ""
        }
        let html =
          $|<div class="srcmark" data-eid="\{eid}"><svg width="14" height="13" viewBox="0 0 14 13"><path d="M7 1 L13.5 12 L0.5 12 Z" fill="#16456B" stroke="#F7F7F5" stroke-width="1.2"/></svg><span class="srcmark-name">\{escape_html(mark.name+suffix)}</span></div>
        {
          "className": "srcmark-wrap",
          "html": html,
          "iconSize": [14, 13],
          "iconAnchor": [7, 7],
        }
      } else {
        let html =
          $|<div class="recmark-row"><div class="recmark" data-eid="\{eid}"></div><span class="recmark-name" data-eid="\{eid}">\{escape_html(mark.name)}</span></div>
        {
          "className": "recmark-wrap",
          "html": html,
          "iconSize": [12, 12],
          "iconAnchor": [6, 6],
        }
      }
      attach(
        pin(mark.loc, icon, {
          "interactive": false,
          "pane": "markPane",
          "keyboard": false,
        }),
        group(if source { "sources" } else { "recharges" }),
      )
    }
  }
  for s in data.systems {
    draw(s.id, s.sources, true)
    draw(s.id, s.recharges, false)
  }
  for s in data.lakes {
    draw(s.id, s.sources, true)
    draw(s.id, s.recharges, false)
  }
}

///|
fn geometry(
  name : String,
  path : Array[Array[Double]],
  style : Json,
  layer~ : String = "base",
) -> @js.Value {
  let shape = leaflet(name, [options(Json(path)), options(style)])
  attach(shape, group(layer))
  shape
}

///|
fn build_water(data : WaterData) -> Unit {
  for name in ["base", "labels", "sources", "recharges"] {
    invoke(group(name), "clearLayers", [])
  }
  atlas.lines.clear()
  atlas.lakes.clear()
  ignore(
    geometry("polyline", data.ring6, {
      "color": "#111",
      "weight": 1.4,
      "opacity": 0.5,
      "pane": "ringPane",
      "interactive": false,
    }),
  )
  for path in data.ring5 {
    ignore(
      geometry("polyline", path, {
        "color": "#707070",
        "weight": 1,
        "opacity": 0.35,
        "dashArray": "3 5",
        "pane": "ringPane",
        "interactive": false,
      }),
    )
  }
  let style : Json = { "interactive": false, "pane": "markPane" }
  attach(
    pin(
      [39.745, 116.595],
      { "className": "ring-label", "html": "六环路", "iconSize": [60, 16] },
      style,
    ),
    group("base"),
  )
  for lake in data.lakes {
    atlas.lakes[lake.id] = lake.polys.map(ring => {
      geometry("polygon", ring, {
        "color": "#7FA0C2",
        "weight": 1,
        "opacity": 0.9,
        "fillColor": "#A9C6DF",
        "fillOpacity": 0.75,
        "pane": "waterPane",
        "interactive": false,
      })
    })
    if lake.label.length() >= 2 {
      attach(
        pin(
          lake.label,
          {
            "className": "lake-label",
            "html": escape_html(lake.name),
            "iconSize": [80, 16],
            "iconAnchor": [40, 8],
          },
          style,
        ),
        group("base"),
      )
    }
  }
  for river in data.systems {
    let cat = category(data, river.cat)
    atlas.lines[river.id] = river.paths.map(path => {
      geometry("polyline", path, {
        "color": river_color(cat.color),
        "weight": cat.weight,
        "opacity": 0.92,
        "dashArray": cat.dash,
        "lineCap": "butt",
        "pane": "waterPane",
        "interactive": false,
      })
    })
    if river.cat != "ext" && river.label.length() >= 2 {
      let major = major_labels.contains(river.id)
      let class_name = if major { "river-label" } else { "river-label minor" }
      let marker = pin(
        river.label,
        {
          "className": class_name,
          "html": escape_html(river.name),
          "iconSize": [90, 16],
          "iconAnchor": [45, 8],
        },
        style,
      )
      attach(marker, group(if major { "base" } else { "labels" }))
    }
  }
  set_layer(atlas.map, group("labels"), map_zoom() >= 12)
  refresh_arrows(data, map_zoom())
  draw_marks(data)
  if !atlas.selected.is_empty() {
    highlight_water()
  }
}

///|
fn highlight_water() -> Unit {
  guard defined(atlas.map) && atlas.water is Some(data) else { return }
  invoke(group("highlight"), "clearLayers", [])
  invoke(group("snap"), "clearLayers", [])
  let chain = Set::from_array(atlas.chain)
  let active = !atlas.selected.is_empty()
  for id, lines in atlas.lines {
    let opacity = if !active {
      0.92
    } else if chain.contains(id) {
      0.0
    } else {
      0.15
    }
    for line in lines {
      invoke(line, "setStyle", [options({ "opacity": opacity })])
    }
  }
  for id, rings in atlas.lakes {
    let style : Json = if !active {
      { "opacity": 0.9, "fillOpacity": 0.75 }
    } else if chain.contains(id) {
      { "opacity": 0, "fillOpacity": 0 }
    } else {
      { "opacity": 0.12, "fillOpacity": 0.1 }
    }
    for ring in rings {
      invoke(ring, "setStyle", [options(style)])
    }
  }
  let labels = call(global("document"), "querySelectorAll", [
    web(".srcmark, .recmark, .recmark-name"),
  ])
  invoke(labels, "forEach", [
    web((el : @js.Value) => {
      let on = chain.contains(prop(prop(el, "dataset"), "eid").to_string())
      prop(el, "style").set_with_string(
        "opacity",
        if !active {
          ""
        } else if on {
          "1"
        } else {
          "0.15"
        },
      )
      css_toggle(el, "hl", active && on)
    }),
  ])
  invoke(group("arrows"), "eachLayer", [
    web((marker : @js.Value) => {
      invoke(marker, "setOpacity", [web(if active { 0.12 } else { 1.0 })])
    }),
  ])
  if !active {
    return
  }
  for id in atlas.chain {
    if data.find_system(id) is Some(river) {
      let weight = category(data, river.cat).weight
      for path in river.paths {
        for style in [("#F7F7F5", weight + 5.5), ("#0033CC", weight + 2)] {
          ignore(
            geometry(
              "polyline",
              path,
              {
                "color": style.0,
                "weight": style.1,
                "opacity": 1,
                "pane": "hlPane",
                "interactive": false,
                "lineCap": "butt",
              },
              layer="highlight",
            ),
          )
        }
      }
      if river.cat != "ext" {
        draw_arrows(data, river, 2.6, true)
      }
    }
    if data.find_lake(id) is Some(lake) {
      for ring in lake.polys {
        ignore(
          geometry(
            "polygon",
            ring,
            {
              "color": "#0033CC",
              "weight": 2.5,
              "opacity": 1,
              "fillColor": "#0033CC",
              "fillOpacity": 0.28,
              "pane": "hlPane",
              "interactive": false,
            },
            layer="highlight",
          ),
        )
      }
    }
  }
  if atlas.snap is Some(point) {
    attach(
      pin(
        point,
        {
          "className": "snapdot-wrap",
          "html": "<div class=\"snapdot\"></div>",
          "iconSize": [16, 16],
          "iconAnchor": [8, 8],
        },
        { "interactive": false, "pane": "snapPane", "keyboard": false },
      ),
      group("snap"),
    )
  }
}

///|
pub fn glue_select(
  sel : String,
  chain_json : String,
  snap_lat : Double,
  snap_lng : Double,
  has_snap : Bool,
) -> Unit {
  atlas.selected = sel
  atlas.chain = @json.from_json(@json.parse(chain_json)) catch { _ => [] }
  atlas.snap = if has_snap { Some([snap_lat, snap_lng]) } else { None }
  highlight_water()
}

///|
pub fn glue_clear() -> Unit {
  atlas.selected = ""
  atlas.chain = []
  atlas.snap = None
  highlight_water()
}
