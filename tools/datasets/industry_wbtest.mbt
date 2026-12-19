///|
test "industry publication requires bound trial sources and fixed scope" {
  assert_true(industry_action(["validate"]) is { "valid": true, .. })
  let raw = @rt.read(INDUSTRY + "data.json")
  let d = @industry.read_atlas(raw)
  assert_true(!d.trials.is_empty() && !d.map.leads.is_empty())
  for
    bad in [
      { ..d, map: { ..d.map, team_size: 2, }, },
      { ..d, map: { ..d.map, district: "cn-bj", }, },
      { ..d, map: { ..d.map, leads: [], }, },
      { ..d, trials: [{ ..d.trials[0], decision: "approved", }], },
    ] {
    try @industry.read_atlas(ToJson::to_json(bad).stringify()) catch {
      _ => continue
    } noraise {
      _ => fail("Invalid release accepted")
    }
  }
}
