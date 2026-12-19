///|
#derive(FromJson, ToJson)
pub(all) struct Lead {
  id : String
  title : String
  sector : String
  supplier : String
  locality : String
  area : String
  project : String
  amount : String
  buyer : String
  region : String
  published : String
  url : String
  digest : String
  kind : String
}

///|
#derive(FromJson, ToJson)
pub(all) struct MapData {
  contract : String
  district : String
  team_size : Int32
  focus : String
  version : String
  as_of : String
  leads : Array[Lead]
}

///|
pub fn focus_matches(focus : String, title : String) -> Bool {
  let s = sector(title)
  s != "" && (focus == "both" || focus == s)
}

///|
pub fn area(address : String) -> String {
  for name in ["未来科学城", "科技园区永安路", "龙域北街"] {
    if address.contains(name) {
      return name
    }
  }
  "昌平区"
}

///|
fn digest(s : String) -> Bool {
  s.length() == 64 && s.iter().all(c => c is ('0'..<='9' | 'a'..<='f'))
}

///|
pub fn decode(raw : String) -> MapData raise {
  let json = @json.parse(raw, reject_duplicate_keys=true)
  let d : MapData = @json.from_json(json)
  guard ToJson::to_json(d) == json &&
    d.contract == "moonprop.industry.v1" &&
    d.district == "cn-bj-changping" &&
    d.team_size == 1 &&
    digest(d.version) &&
    d.focus is ("both" | "semiconductor" | "compute-power") &&
    d.leads.length() <= 2000 else {
    fail("Invalid industry snapshot")
  }
  let ids = Set([])
  for l in d.leads {
    let source_ok = match l.kind {
      "reviewed_award" =>
        l.url.has_prefix("https://www.ccgp.gov.cn/cggg/") &&
        l.url.has_suffix("_" + l.id + ".htm")
      "supplier_award" =>
        l.url.has_prefix("https://www.ggzy.gov.cn/information/deal/html/b/") &&
        l.url.has_suffix("/" + l.id + ".html")
      _ => false
    }
    guard source_ok &&
      !l.url.contains("..") &&
      !l.url.contains("?") &&
      !l.url.contains("#") &&
      l.locality == "北京市昌平区" &&
      l.area == area(l.area) &&
      digest(l.digest) &&
      l.published <= d.as_of &&
      !ids.contains(l.id) &&
      !l.supplier.is_empty() &&
      l.sector == sector(l.title) &&
      focus_matches(d.focus, l.title) else {
      fail("Invalid lead")
    }
    ids.insert(l.id)
  }
  d
}
