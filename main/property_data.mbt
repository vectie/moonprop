///| Review-gated real-estate candidate types and filter semantics.

///|
#derive(FromJson)
pub struct PropertyDossierFact {
  label : String
  value : String
  evidence : String
}

///|
#derive(FromJson)
pub struct PropertyDossierMilestone {
  date : String
  event : String
  detail : String
  evidence : String
}

///|
#derive(FromJson)
pub struct PropertyDossier {
  format_version : String
  overview : String
  project_facts : Array[PropertyDossierFact]
  land_planning : Array[PropertyDossierFact]
  location_access : Array[PropertyDossierFact]
  product : Array[PropertyDossierFact]
  timeline : Array[PropertyDossierMilestone]
  strengths : Array[String]
  risks : Array[String]
  next_checks : Array[String]
}

///|
#derive(FromJson)
pub struct PropertyProject {
  id : String
  name : String
  developer : String
  display_name : String
  district : String
  submarket : String
  location : Array[Double]
  location_precision : String
  address : String
  location_match : String
  location_source : String
  location_checked_at : String
  baidu_uid : String
  baidu_url : String
  baidu_bd09mc : Array[Double]
  coordinate_conversion : String
  cover_radius_m : Int32
  cover_precision : String
  price_min_wan_sqm : Double
  price_max_wan_sqm : Double
  area_min_sqm : Int32
  area_max_sqm : Int32
  total_min_wan : Int32
  total_max_wan : Int32
  claimed_launch : String
  claimed_status : String
  layout_claim : String
  summary : String
  source_sections : Array[String]
  verification_status : String
  verification_note : String
  dossier : PropertyDossier?
}

///|
pub fn dossier_evidence_label(evidence : String) -> String {
  match evidence {
    "submitted" => "来源声称"
    "derived" => "数据整理"
    "map-verified" => "地图核验"
    "conflicted" => "存在冲突"
    _ => "待补资料"
  }
}

///|
#derive(FromJson)
pub struct PropertyData {
  dataset_id : String
  version : String
  captured_at : String
  currency : String
  projects : Array[PropertyProject]
}

///|
pub fn PropertyData::find_project(
  self : PropertyData,
  id : String,
) -> PropertyProject? {
  self.projects.iter().find_first(fn(project) { project.id == id })
}

///|
pub fn matches_property_query(
  project : PropertyProject,
  query : String,
) -> Bool {
  let needle = query.trim().to_lower()
  needle == "" ||
  project.name.to_lower().contains(needle) ||
  project.developer.to_lower().contains(needle) ||
  project.display_name.to_lower().contains(needle) ||
  project.district.to_lower().contains(needle) ||
  project.submarket.to_lower().contains(needle)
}

///|
pub fn property_matches(
  project : PropertyProject,
  query : String,
  district : String,
  min_area : Int32,
  max_total : Int32,
  evidence : String,
) -> Bool {
  let evidence_ok = match evidence {
    "partially-verified" => project.verification_status == "partially-verified"
    "exclude-conflicts" => project.verification_status != "conflicted"
    _ => true
  }
  matches_property_query(project, query) &&
  (district == "" || project.district == district) &&
  project.area_max_sqm >= min_area &&
  project.total_min_wan <= max_total &&
  evidence_ok
}

///|
pub fn property_result_ids(
  data : PropertyData,
  query : String,
  district : String,
  min_area : Int32,
  max_total : Int32,
  evidence : String,
) -> Array[String] {
  let matches = data.projects.filter(fn(project) {
    property_matches(project, query, district, min_area, max_total, evidence)
  })
  matches.sort_by_key(fn(project) { project.total_min_wan })
  matches.map(fn(project) { project.id })
}

///|
pub fn string_array_json(values : Array[String]) -> String {
  "[" + values.map(fn(value) { "\"" + value + "\"" }).join(",") + "]"
}

///|
pub fn evidence_label(status : String) -> String {
  match status {
    "partially-verified" => "部分核验"
    "conflicted" => "存在冲突"
    _ => "待核验"
  }
}

///|
pub fn location_match_label(match_quality : String) -> String {
  match match_quality {
    "exact-name" => "百度同名 POI"
    "normalized-name" => "百度规范名 POI"
    "sales-center" => "百度营销中心"
    "conflicting-address" => "地址与提交板块冲突"
    _ => "关联名称待复核"
  }
}
