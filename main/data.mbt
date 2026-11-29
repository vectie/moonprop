///| 数据类型定义：水系、湖泊、来源标记

///|
#derive(FromJson)
pub struct CatInfo {
  label : String
  color : String
  weight : Double
  dash : String
}

///|
#derive(FromJson)
pub struct Mark {
  name : String
  loc : Array[Double]
  note : String
  external : Bool
  virt : Bool
}

///|
#derive(FromJson)
pub struct WaterSystem {
  id : String
  name : String
  cat : String
  km : Double
  paths : Array[Array[Array[Double]]]
  label : Array[Double]
  desc : String
  outflow : String
  inflows : Array[String]
  sources : Array[Mark]
  recharges : Array[Mark]
  notes : String
  approx : Bool
}

///|
#derive(FromJson)
pub struct Lake {
  id : String
  name : String
  polys : Array[Array[Array[Double]]]
  label : Array[Double]
  cat : String
  inflows : Array[String]
  desc : String
  sources : Array[Mark]
  recharges : Array[Mark]
  outflow : String
  notes : String
  approx : Bool
}

///|
#derive(FromJson)
pub struct WaterData {
  ring6 : Array[Array[Double]]
  ring5 : Array[Array[Array[Double]]]
  categories : Map[String, CatInfo]
  systems : Array[WaterSystem]
  lakes : Array[Lake]
}

///|
/// 统一实体视图（河流或湖泊）
pub struct Entity {
  id : String
  name : String
  cat : String
  km : Double
  desc : String
  outflow : String
  inflows : Array[String]
  sources : Array[Mark]
  recharges : Array[Mark]
  notes : String
  approx : Bool
  is_lake : Bool
}

///|
pub fn WaterData::find_system(self : WaterData, id : String) -> WaterSystem? {
  self.systems.iter().find_first(fn(s) { s.id == id })
}

///|
pub fn WaterData::find_lake(self : WaterData, id : String) -> Lake? {
  self.lakes.iter().find_first(fn(l) { l.id == id })
}

///|
pub fn WaterData::entity(self : WaterData, id : String) -> Entity? {
  match self.find_system(id) {
    Some(s) =>
      Some({
        id: s.id,
        name: s.name,
        cat: s.cat,
        km: s.km,
        desc: s.desc,
        outflow: s.outflow,
        inflows: s.inflows,
        sources: s.sources,
        recharges: s.recharges,
        notes: s.notes,
        approx: s.approx,
        is_lake: false,
      })
    None =>
      match self.find_lake(id) {
        Some(l) =>
          Some({
            id: l.id,
            name: l.name,
            cat: l.cat,
            km: 0.0,
            desc: l.desc,
            outflow: l.outflow,
            inflows: l.inflows,
            sources: l.sources,
            recharges: l.recharges,
            notes: l.notes,
            approx: l.approx,
            is_lake: true,
          })
        None => None
      }
  }
}

///|
pub fn WaterData::cat_info(self : WaterData, cat : String) -> CatInfo {
  match self.categories.get(cat) {
    Some(c) => c
    None => { label: cat, color: "#2E6C9C", weight: 3.0, dash: "", }
  }
}

///|
pub fn WaterData::cat_label(self : WaterData, cat : String) -> String {
  match self.categories.get(cat) {
    Some(c) => c.label
    None => cat
  }
}
