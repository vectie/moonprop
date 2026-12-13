///|
test "canonical water network validates, query walks all upstream records, and cycles and unsafe paths refuse" {
  let data = @rt.load(WATER + "data.json")
  assert_true(validate_water(data) is { "valid": true, .. })
  let result = query_data(data, "BEIYUN", true)
  assert_true(
    result
    is { "matches": [{ "upstream_entity_ids": ["beiyun", ..], .. }, ..], .. },
  )
  let item : Json = {
    "id": "a",
    "label": [1, 2],
    "paths": [[[1, 2], [2, 3]]],
    "inflows": ["a"],
  }
  let invalid : Json = {
    "systems": [
      item,
      { "id": "../unsafe", "inflows": ["missing"], "label": [] },
    ],
    "lakes": [],
    "categories": {},
  }
  let errors = validate_water(invalid).stringify()
  for
    pattern in [
      "unsafe", "missing inflow", "inflow cycle", "expected [latitude, longitude]",
    ] {
    assert_true(errors.contains(pattern))
  }
}

///|
test "property filters check location precision, unique identifiers and bounded ranges" {
  let data = @rt.load(PROPERTY + "data.json")
  assert_true(validate_properties(data) is { "valid": true, .. })
  let row = @rt.array(data, "projects")[0]
  let broken = @rt.merge(row, {
    "location": [0, 0],
    "area_min_sqm": 99999,
    "location_precision": "estimated",
    "baidu_uid": "xy",
    "dossier": null,
  })
  let errors = validate_properties(
    @rt.merge(data, { "projects": [row, broken] }),
  ).stringify()
  for
    pattern in [
      "duplicate project", "invalid Beijing", "area_min_sqm exceeds", "precision",
      "invalid Baidu UID", "missing versioned",
    ] {
    assert_true(errors.contains(pattern))
  }
  assert_eq(dossier(row), @rt.get(row, "dossier"))
  assert_true(enrich(data, false) is { "project_count": 34, .. })
}

///|
test "resale validation keeps mixed cohorts separate and rejects out-of-area and orphan locations" {
  let row : Json = {
    "id": "a",
    "qualifying_completion_years": [2016],
    "excluded_completion_years": [2015],
  }
  let locations : Json = { "locations": [{ "id": "a", "location": [40, 116] }] }
  assert_true(
    validate_resale({ "communities": [row] }, locations)
    is { "valid": true, .. },
  )
  let bad : Json = {
    "communities": [@rt.merge(row, { "excluded_completion_years": [2016] })],
  }
  let errors = validate_resale(bad, {
    "locations": [{ "id": "a", "location": [0, 0] }, { "id": "b" }],
  }).stringify()
  for detail in ["excluded year", "invalid Beijing", "orphan"] {
    assert_true(errors.contains(detail))
  }
}
