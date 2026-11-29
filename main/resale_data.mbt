///| Review-gated resale-community build-year candidates for the map.

///|
#derive(FromJson)
pub struct ResaleCommunity {
  id : String
  name : String
  district : String
  submarket : String
  address : String
  property_type : String
  reported_completion_years : Array[Int32]
  qualifying_completion_years : Array[Int32]
  excluded_completion_years : Array[Int32]
  qualifying_scope_note : String
  scope_resolution : String
  evidence_status : String
  location : Array[Double]
  location_precision : String
  location_source : String
  location_evidence_name : String
  location_checked_at : String
  coordinate_system : String
}

///|
#derive(FromJson)
pub struct ResaleData {
  dataset_id : String
  version : String
  captured_at : String
  city : String
  collection_scope : String
  communities : Array[ResaleCommunity]
}

///|
pub fn ResaleData::find_community(
  self : ResaleData,
  id : String,
) -> ResaleCommunity? {
  self.communities.iter().find_first(fn(community) { community.id == id })
}

///|
pub fn ResaleData::district_count(self : ResaleData) -> Int32 {
  let districts : Array[String] = []
  self.communities.each(fn(community) {
    if !districts.contains(community.district) {
      districts.push(community.district)
    }
  })
  districts.length()
}

///|
pub fn completion_years_text(years : Array[Int32]) -> String {
  years.map(fn(year) { year.to_string() }).join("、")
}

///|
pub fn ResaleCommunity::is_mixed_year(self : ResaleCommunity) -> Bool {
  !self.excluded_completion_years.is_empty()
}

///|
pub fn resale_location_label(precision : String) -> String {
  match precision {
    "community-poi" | "community-area-centroid" => "小区中心点"
    "address-point" | "address-nearby" => "地址定位"
    "related-community-centroid" => "关联小区定位"
    "street-approximate" => "道路近似点"
    "village-centroid" | "submarket-centroid" => "板块近似点"
    "submarket-landmark" => "板块地标点"
    "related-developer-poi" => "关联主体定位"
    _ => "近似定位"
  }
}

///|
pub fn resale_evidence_label(status : String) -> String {
  if status == "cross-portal-supported" {
    "双平台线索"
  } else {
    "平台年限线索"
  }
}
