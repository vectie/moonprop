///|
test "resale data preserves the inclusive 2016 boundary and mixed cohorts" {
  let raw =
    #|{
    #|  "dataset_id":"moonprop.real-estate.beijing-resale-communities",
    #|  "version":"1.0.0",
    #|  "captured_at":"2026-08-09",
    #|  "city":"北京市",
    #|  "collection_scope":"test",
    #|  "communities":[{
    #|    "id":"mixed",
    #|    "name":"混合小区",
    #|    "district":"丰台区",
    #|    "submarket":"测试",
    #|    "address":"",
    #|    "property_type":"residential",
    #|    "reported_completion_years":[2015,2016,2019],
    #|    "qualifying_completion_years":[2016,2019],
    #|    "excluded_completion_years":[2015],
    #|    "qualifying_scope_note":"仅2016及2019年部分纳入。",
    #|    "scope_resolution":"mixed-years-building-map-unresolved",
    #|    "evidence_status":"portal-reported",
    #|    "location":[39.9,116.4],
    #|    "location_precision":"street-approximate",
    #|    "location_source":"test",
    #|    "location_evidence_name":"test",
    #|    "location_checked_at":"2026-08-09",
    #|    "coordinate_system":"WGS84"
    #|  }]
    #|}
  let decoded : ResaleData = @json.from_json(@json.parse(raw))
  let community = decoded.communities[0]
  inspect(community.is_mixed_year(), content="true")
  inspect(
    completion_years_text(community.qualifying_completion_years),
    content="2016、2019",
  )
  inspect(
    resale_location_label(community.location_precision),
    content="道路近似点",
  )
}
