///| 溯源逻辑：上游链、下游、最近水体吸附、包围盒

///|
/// 境外衔接段映射
fn ext_of(id : String) -> String? {
  match id {
    "jingmi" => Some("jingmi_ext")
    "wenyu" => Some("wenyu_ext")
    "yongdingyin" => Some("yongyin_ext")
    _ => None
  }
}

///|
/// 含自身的全部上游实体 id，按数据中声明的汇入顺序稳定展开。
pub fn upstream_chain(data : WaterData, id : String) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  let ordered : Array[String] = []
  fn visit(current : String) -> Unit {
    if seen.contains(current) {
      return
    }
    seen[current] = true
    ordered.push(current)
    match ext_of(current) {
      Some(external) => visit(external)
      None => ()
    }
    match data.entity(current) {
      Some(entity) => entity.inflows.each(visit)
      None => ()
    }
  }

  visit(id)
  ordered
}

///|
/// 图上直接下游
pub fn downstream_of(data : WaterData, id : String) -> Array[String] {
  let out : Array[String] = []
  data.systems.each(fn(s) { if s.inflows.contains(id) { out.push(s.id) } })
  data.lakes.each(fn(l) { if l.inflows.contains(id) { out.push(l.id) } })
  out
}

///|
let kx : Double = 88.0

///|
let ky : Double = 111.0

///|
fn nearest_on_seg(
  plat : Double,
  plng : Double,
  a : Array[Double],
  b : Array[Double],
) -> (Double, Double, Double) {
  let px = plng * kx
  let py = plat * ky
  let ax = a[1] * kx
  let ay = a[0] * ky
  let bx = b[1] * kx
  let by = b[0] * ky
  let dx = bx - ax
  let dy = by - ay
  let len2 = dx * dx + dy * dy
  let mut t = if len2 == 0.0 {
    0.0
  } else {
    ((px - ax) * dx + (py - ay) * dy) / len2
  }
  if t < 0.0 {
    t = 0.0
  }
  if t > 1.0 {
    t = 1.0
  }
  let qx = ax + t * dx
  let qy = ay + t * dy
  let d = @math.hypot(px - qx, py - qy)
  (qy / ky, qx / kx, d)
}

///|
fn point_in_ring(
  plat : Double,
  plng : Double,
  ring : Array[Array[Double]],
) -> Bool {
  let mut inside = false
  let n = ring.length()
  if n < 3 {
    return false
  }
  let mut j = n - 1
  for i in 0..<n {
    let yi = ring[i][0]
    let xi = ring[i][1]
    let yj = ring[j][0]
    let xj = ring[j][1]
    if (yi > plat) != (yj > plat) &&
      plng < (xj - xi) * (plat - yi) / (yj - yi) + xi {
      inside = !inside
    }
    j = i
  }
  inside
}

///|
/// 最近水体：(实体id, 吸附lat, 吸附lng, 距离km)
pub fn nearest_water(
  data : WaterData,
  plat : Double,
  plng : Double,
) -> (String, Double, Double, Double)? {
  let mut best_id = ""
  let mut best_lat = 0.0
  let mut best_lng = 0.0
  let mut best_d = 1.0e18
  data.systems.each(fn(s) {
    if s.cat == "ext" {
      return
    }
    s.paths.each(fn(path) {
      let mut i = 0
      while i + 1 < path.length() {
        let (qlat, qlng, d) = nearest_on_seg(plat, plng, path[i], path[i + 1])
        if d < best_d {
          best_d = d
          best_id = s.id
          best_lat = qlat
          best_lng = qlng
        }
        i = i + 1
      }
    })
  })
  data.lakes.each(fn(l) {
    let mut inside = false
    l.polys.each(fn(ring) {
      if point_in_ring(plat, plng, ring) {
        inside = true
      }
    })
    if inside {
      if 0.0 < best_d {
        best_d = 0.0
        best_id = l.id
        best_lat = plat
        best_lng = plng
      }
      return
    }
    l.polys.each(fn(ring) {
      let mut i = 0
      while i + 1 < ring.length() {
        let (qlat, qlng, d) = nearest_on_seg(plat, plng, ring[i], ring[i + 1])
        if d < best_d {
          best_d = d
          best_id = l.id
          best_lat = qlat
          best_lng = qlng
        }
        i = i + 1
      }
    })
  })
  if best_id == "" {
    None
  } else {
    Some((best_id, best_lat, best_lng, best_d))
  }
}

///|
/// 溯源链包围盒（含非境外示意的源头标记）
pub fn chain_bounds(
  data : WaterData,
  chain : Array[String],
) -> (Double, Double, Double, Double)? {
  let mut min_lat = 90.0
  let mut max_lat = -90.0
  let mut min_lng = 180.0
  let mut max_lng = -180.0
  let mut any = false
  fn eat(p : Array[Double]) -> Unit {
    any = true
    if p[0] < min_lat {
      min_lat = p[0]
    }
    if p[0] > max_lat {
      max_lat = p[0]
    }
    if p[1] < min_lng {
      min_lng = p[1]
    }
    if p[1] > max_lng {
      max_lng = p[1]
    }
  }

  chain.each(fn(id) {
    match data.find_system(id) {
      Some(s) => s.paths.each(fn(path) { path.each(eat) })
      None => ()
    }
    match data.find_lake(id) {
      Some(l) => l.polys.each(fn(ring) { ring.each(eat) })
      None => ()
    }
    match data.entity(id) {
      Some(ent) =>
        ent.sources.each(fn(so) {
          if !so.virt && so.loc.length() >= 2 {
            eat(so.loc)
          }
        })
      None => ()
    }
  })
  if any {
    Some((min_lat, min_lng, max_lat, max_lng))
  } else {
    None
  }
}

///|
/// 溯源链 JSON（供地图胶水层）
pub fn chain_json(chain : Array[String]) -> String {
  let buf = StringBuilder::StringBuilder()
  buf.write_char('[')
  chain.eachi(fn(i, id) {
    if i > 0 {
      buf.write_char(',')
    }
    buf.write_char('"')
    buf.write_string(id)
    buf.write_char('"')
  })
  buf.write_char(']')
  buf.to_string()
}
