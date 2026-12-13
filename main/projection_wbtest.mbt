///|
test "WGS-84 Beijing samples survive round trips through Baidu BD-09MC" {
  let points : Array[@geodesy.Coordinate] = [
    { lat: 39.905, lng: 116.42, },
    { lat: 40.085658, lng: 116.223554, },
    { lat: 39.786389, lng: 116.298288, },
  ]
  for point in points {
    let restored = @geodesy.baidu_to_wgs(@geodesy.wgs_to_baidu(point))
    assert_true((restored.lng - point.lng).abs() < 2.0e-6)
    assert_true((restored.lat - point.lat).abs() < 2.0e-6)
  }
}

///|
test "every local projected marker agrees with its preserved Baidu POI" {
  let fs = call(global("process"), "getBuiltinModule", [web("fs")])
  let raw = call(fs, "readFileSync", [
    web("public/propertydata.json"),
    web("utf8"),
  ]).to_string()
  let data = decode_property_data(raw).unwrap()
  assert_true(!data.projects.is_empty())
  for p in data.projects {
    let point = @geodesy.wgs_to_baidu({
      lat: p.location[0],
      lng: p.location[1],
    })
    assert_true(
      @math.hypot(point.lng - p.baidu_bd09mc[0], point.lat - p.baidu_bd09mc[1]) <
      90,
    )
  }
}

///|
test "north-positive tile rows use floor after flipping the Leaflet axis" {
  for zoom in 10..<17 {
    let span = @math.pow(2, 18.0 - zoom.to_double()) * 256
    let row = @geodesy.baidu_row((-4823070.0 / span).floor().to_int())
    assert_eq(row, (4823070.0 / span).floor().to_int())
    if zoom == 15 {
      assert_eq(row, 2355)
    }
  }
}

///|
test "flow markers follow downstream direction across zero-length edges" {
  let data = fixture_data()
  let river = data.find_system("upper").unwrap()
  let path = oriented_paths(data, river)[0]
  assert_eq(path[1], [0.0, 0.0])
  let angles : Array[Double] = []
  flow_arrows([[path[0], path[0], path[1]]], 50, (_, angle) => {
    angles.push(angle)
  })
  assert_eq(angles, [180.0, 180.0])
}

///|
test "launch palettes use snapshot month, escaped text and explicit status" {
  assert_eq(launch_info("2026-09", "在售", "2026-08-02").key, "not-opened")
  assert_eq(launch_info("2026-08", "在售", "2026-08-02").key, "2026")
  assert_eq(
    launch_info("2025年", "待开盘", "2026-08-02").label,
    "尚未开盘",
  )
  assert_eq(launch_info("test20240", "", "").key, "other")
  assert_eq(escape_html("<b>\"月\"'&"), "&lt;b&gt;&quot;月&quot;&#39;&amp;")
  assert_eq(river_color("red;"), "#2E6C9C")
  assert_eq(river_color("#f1B3bb"), "#f1B3bb")
}
