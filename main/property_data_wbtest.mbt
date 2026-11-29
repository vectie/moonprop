///|
fn fixture_property(
  id : String,
  name : String,
  district : String,
  min_area : Int32,
  max_area : Int32,
  min_total : Int32,
  status : String,
) -> PropertyProject {
  {
    id,
    name,
    developer: "测试开发商",
    display_name: "测试开发商·" + name,
    district,
    submarket: "测试板块",
    location: [39.9, 116.4],
    location_precision: "baidu-poi-center-converted-wgs84",
    address: "北京市测试路1号",
    location_match: "exact-name",
    location_source: "Baidu Maps POI",
    location_checked_at: "2026-08-08",
    baidu_uid: "000000000000000000000000",
    baidu_url: "https://map.baidu.com/poi/test",
    baidu_bd09mc: [12900000.0, 4800000.0],
    coordinate_conversion: "BD09MC → BD-09 → GCJ-02 → WGS84",
    cover_radius_m: 180,
    cover_precision: "visual-radius-not-parcel-boundary",
    price_min_wan_sqm: 5.0,
    price_max_wan_sqm: 6.0,
    area_min_sqm: min_area,
    area_max_sqm: max_area,
    total_min_wan: min_total,
    total_max_wan: min_total + 200,
    claimed_launch: "2025",
    claimed_status: "在售（来源声称）",
    layout_claim: "待核",
    summary: "fixture",
    source_sections: [district],
    verification_status: status,
    verification_note: "fixture",
    dossier: None,
  }
}

///|
fn fixture_property_data() -> PropertyData {
  {
    dataset_id: "moonprop.real-estate.beijing-new-homes",
    version: "1.0.0",
    captured_at: "2026-08-08",
    currency: "CNY",
    projects: [
      fixture_property(
        "fit", "合适项目", "海淀区", 80, 120, 800, "partially-verified",
      ),
      fixture_property(
        "small", "面积不足", "海淀区", 70, 90, 500, "unverified",
      ),
      fixture_property(
        "costly", "预算不足", "丰台区", 120, 150, 1100, "conflicted",
      ),
    ],
  }
}

///|
test "property filters use range intersection rather than pretending units exist" {
  let data = fixture_property_data()
  inspect(
    property_result_ids(data, "", "", 100, 1000, "all").join(","),
    content="fit",
  )
  inspect(
    property_result_ids(data, "", "海淀区", 80, 1000, "all").join(","),
    content="small,fit",
  )
}

///|
test "property evidence filters expose conflicts" {
  let data = fixture_property_data()
  inspect(
    property_result_ids(data, "", "", 0, 2000, "partially-verified").join(","),
    content="fit",
  )
  inspect(
    property_result_ids(data, "", "", 0, 2000, "exclude-conflicts").join(","),
    content="small,fit",
  )
}

///|
test "property query covers name district and submarket" {
  let project = fixture_property(
    "fit", "嘉华天珺", "海淀区", 100, 120, 800, "partially-verified",
  )
  assert_true(matches_property_query(project, "嘉华"))
  assert_true(matches_property_query(project, "开发商"))
  assert_true(matches_property_query(project, " 海淀 "))
  assert_false(matches_property_query(project, "通州"))
}

///|
test "property marker ids serialize as constrained JSON" {
  inspect(string_array_json(["alpha", "beta"]), content="[\"alpha\",\"beta\"]")
}

///|
test "property price labels interpolate submitted values" {
  let project = fixture_property(
    "fit", "合适项目", "海淀区", 80, 120, 800, "partially-verified",
  )
  inspect(price_text(project), content="5—6 万/㎡")
}

///|
test "property location labels keep ambiguous POIs visible" {
  inspect(location_match_label("exact-name"), content="百度同名 POI")
  inspect(
    location_match_label("conflicting-address"),
    content="地址与提交板块冲突",
  )
}

///|
test "property dossier evidence labels keep uncertainty visible" {
  inspect(dossier_evidence_label("submitted"), content="来源声称")
  inspect(dossier_evidence_label("map-verified"), content="地图核验")
  inspect(dossier_evidence_label("conflicted"), content="存在冲突")
  inspect(dossier_evidence_label("unverified"), content="待补资料")
}

///|
test "property JSON decoding accepts the application contract" {
  let raw =
    #|{"dataset_id":"moonprop.real-estate.beijing-new-homes","version":"1.2.0","captured_at":"2026-08-08","currency":"CNY","projects":[{"id":"fit","name":"合适项目","developer":"测试开发商","display_name":"测试开发商·合适项目","district":"海淀区","submarket":"测试板块","location":[39.9,116.4],"location_precision":"baidu-poi-center-converted-wgs84","address":"北京市测试路1号","location_match":"exact-name","location_source":"Baidu Maps POI","location_checked_at":"2026-08-08","baidu_uid":"000000000000000000000000","baidu_url":"https://map.baidu.com/poi/test","baidu_bd09mc":[12900000.0,4800000.0],"coordinate_conversion":"BD09MC → BD-09 → GCJ-02 → WGS84","cover_radius_m":180,"cover_precision":"visual-radius-not-parcel-boundary","price_min_wan_sqm":5.0,"price_max_wan_sqm":6.0,"area_min_sqm":80,"area_max_sqm":120,"total_min_wan":800,"total_max_wan":1000,"claimed_launch":"2025","claimed_status":"在售（来源声称）","layout_claim":"待核","summary":"fixture","source_sections":["海淀区"],"verification_status":"partially-verified","verification_note":"fixture"}]}
  match decode_property_data(raw) {
    Some(data) => {
      assert_eq(data.projects.length(), 1)
      inspect(data.projects[0].name, content="合适项目")
      inspect(
        data.projects[0].display_name,
        content="测试开发商·合适项目",
      )
    }
    None => fail("expected valid property data")
  }
}

///|
test "property JSON decoding fails closed" {
  assert_true(decode_property_data("{not-json") is None)
  assert_true(decode_property_data("{}") is None)
}
