///|
test "upstream traversal has stable declared order" {
  inspect(
    upstream_chain(fixture_data(), "root").join(","),
    content="root,upper",
  )
}

///|
test "nearest selection handles lines and lake interiors" {
  let data = fixture_data()
  match nearest_water(data, 0.05, 0.5) {
    Some((id, _, _, distance)) => {
      inspect(id, content="root")
      assert_true(distance < 6.0)
    }
    None => fail("expected a nearest river")
  }
  match nearest_water(data, 2.5, 2.5) {
    Some((id, _, _, distance)) => {
      inspect(id, content="lake")
      assert_eq(distance, 0.0)
    }
    None => fail("expected a containing lake")
  }
}

///|
test "chain bounds include every selected geometry" {
  match chain_bounds(fixture_data(), ["root", "upper"]) {
    Some((min_lat, min_lng, max_lat, max_lng)) => {
      assert_eq(min_lat, 0.0)
      assert_eq(min_lng, 0.0)
      assert_eq(max_lat, 1.0)
      assert_eq(max_lng, 1.0)
    }
    None => fail("expected bounds")
  }
}
