///|
test "moonpet parses successful and failed bridge replies" {
  debug_inspect(
    moonpet_reply_result("{\"ok\":true,\"reply\":\"  cited answer  \"}"),
    content="Ok(\"cited answer\")",
  )
  debug_inspect(
    moonpet_reply_result("{\"ok\":false,\"error\":\"gateway offline\"}"),
    content="Err(\"gateway offline\")",
  )
}
