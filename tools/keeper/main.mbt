///|
async fn main {
  try {
    match @rt.args() {
      ["serve"] => serve(bounded_env("MOONPROP_PET_PORT", 1, 65535, 4178))
      ["probe", base, expected] =>
        if !probe(base, expected, 1200) {
          @rt.exit_code(1)
        }
      ["live-eval"] => println(evaluate().stringify(indent=2))
      args => println(database_action(args).stringify(indent=2))
    }
  } catch {
    err => @rt.reject(err)
  }
  close_database() catch {
    err => @rt.reject(err)
  }
}
