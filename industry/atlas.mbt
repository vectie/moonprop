///|
/// Advisory research, always displayed separately from the notice.
#derive(ToJson, FromJson)
pub(all) struct Trial {
  entry : String
  source : String
  offer : String
  alternative : String
  next_question : String
  hours : Int32
  price_cny : Int32
  stress_cny : Int32
  decision : String
}

///|
#derive(FromJson, ToJson)
pub(all) struct Atlas {
  map : MapData
  trials : Array[Trial]
}

///|
pub fn read_atlas(raw : String) -> Atlas raise {
  let j = @json.parse(raw, reject_duplicate_keys=true)
  let a : Atlas = @json.from_json(j)
  guard ToJson::to_json(a) == j && a.trials.length() <= 128 else {
    fail("Invalid research export")
  }
  ignore(decode(ToJson::to_json(a.map).stringify()))
  let ids = Set([])
  for t in a.trials {
    guard a.map.leads.any(l => l.id == t.source) &&
      !ids.contains(t.entry) &&
      t.hours is (1..<=32) &&
      t.price_cny is (1..<=20000) &&
      t.decision == "hold" &&
      [t.offer, t.alternative, t.next_question]
      .iter()
      .all(s => s.trim().length() is (1..<=800) && !s.contains("\n")) else {
      fail("Unbound or unsafe trial")
    }
    ids.insert(t.entry)
  }
  a
}
