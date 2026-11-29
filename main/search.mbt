///| Search behavior shared by the view and tests.

///|
pub fn matches_water_query(name : String, query : String) -> Bool {
  let needle = query.trim().to_owned().to_lower()
  needle == "" || name.to_lower().contains(needle)
}

///|
pub fn search_result_ids(data : WaterData, query : String) -> Array[String] {
  let ids : Array[String] = []
  data.systems.each(fn(system) {
    if system.cat != "ext" && matches_water_query(system.name, query) {
      ids.push(system.id)
    }
  })
  data.lakes.each(fn(lake) {
    if matches_water_query(lake.name, query) {
      ids.push(lake.id)
    }
  })
  ids
}

///|
pub fn search_result_count(data : WaterData, query : String) -> Int32 {
  search_result_ids(data, query).length()
}
