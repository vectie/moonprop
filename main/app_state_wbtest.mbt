///|
test "positive route parameter keeps valid input and falls back otherwise" {
  inspect(parse_positive("120", 100), content="120")
  inspect(parse_positive("0", 100), content="100")
  inspect(parse_positive("-4", 100), content="100")
  inspect(parse_positive("not-a-number", 100), content="100")
}
