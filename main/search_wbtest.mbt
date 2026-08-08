///|
test "search is immediate, normalized, and excludes external segments" {
  let data = fixture_data()
  inspect(search_result_ids(data, "").join(","), content="root,upper,lake")
  inspect(search_result_ids(data, " river ").join(","), content="root,upper")
  inspect(search_result_ids(data, "LAKE").join(","), content="lake")
  assert_eq(search_result_count(data, "missing"), 0)
}

///|
test "query matching trims whitespace and ignores ASCII case" {
  assert_true(matches_water_query("Blue Lake", " blue "))
  assert_true(matches_water_query("昆明湖", "湖"))
  assert_false(matches_water_query("清河", "湖"))
}
