///|
test "water JSON decoding accepts the application contract" {
  let raw =
    #|{"ring6":[[0,0],[1,1]],"ring5":[],"categories":{},"systems":[],"lakes":[]}
  match decode_water_data(raw) {
    Some(data) => {
      assert_eq(data.ring6.length(), 2)
      assert_eq(data.systems.length(), 0)
      assert_eq(data.lakes.length(), 0)
    }
    None => fail("expected valid water data")
  }
}

///|
test "water JSON decoding fails closed" {
  assert_true(decode_water_data("{not-json") is None)
  assert_true(decode_water_data("{}") is None)
}

///|
test "route value helpers preserve empty versus selected state" {
  assert_true(route_selected("") is None)
  assert_true(route_selected("qinghe") is Some("qinghe"))
  inspect(selected_value(Some("qinghe")), content="qinghe")
}
