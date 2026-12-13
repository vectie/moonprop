///|
pub fn[T] js(value : T) -> @js.Value {
  @js.Value::cast_from(value)
}

///|
pub fn global(key : String) -> @js.Value {
  @js.globalThis.get_with_string(key)
}

///|
pub fn prop(node : @js.Value, key : String) -> @js.Value {
  node.get_with_string(key)
}

///|
pub fn call(
  node : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  node.apply_with_string(key, args)
}

///|
pub fn invoke(
  node : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> Unit {
  ignore(call(node, key, args))
}

///|
pub fn checked(
  node : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> @js.Value raise {
  @js.Error_::wrap(() => call(node, key, args)) catch {
    e => fail(key + ": " + e.to_string())
  }
}

///|
pub fn builtin(name : String) -> @js.Value {
  call(global("process"), "getBuiltinModule", [js(name)])
}

///|
pub fn options(data : Json) -> @js.Value {
  try! @js.Value::from_json(data)
}

///|
pub fn json(data : @js.Value) -> Json raise {
  @json.parse(checked(global("JSON"), "stringify", [data]).to_string())
}

///|
pub fn value_text(data : Json) -> String {
  match data {
    String(s) => s
    Null => ""
    _ => data.stringify()
  }
}

///|
pub fn get(data : Json, key : String) -> Json {
  match data {
    Object(m) => m.get(key).unwrap_or(@json.null)
    _ => @json.null
  }
}

///|
pub fn text(data : Json, key : String) -> String {
  value_text(get(data, key))
}

///|
pub fn array(data : Json, key : String) -> Array[Json] {
  match get(data, key) {
    Array(xs) => xs
    _ => []
  }
}

///|
pub fn merge(base : Json, extra : Json) -> Json {
  guard base is Object(a) && extra is Object(b) else { return base }
  let result = a.copy()
  for k, v in b {
    result[k] = v
  }
  Json(result)
}

///|
pub fn read(path : String) -> String raise {
  checked(builtin("fs"), "readFileSync", [js(path), js("utf8")]).to_string()
}

///|
pub fn exists(path : String) -> Bool {
  call(builtin("fs"), "existsSync", [js(path)]).cast()
}

///|
pub fn load(path : String) -> Json raise {
  @json.parse(read(path), reject_duplicate_keys=true)
}

///|
pub fn write(path : String, value : String) -> Unit raise {
  ignore(
    checked(builtin("fs"), "writeFileSync", [js(path), js(value), js("utf8")]),
  )
}

///|
pub fn save(path : String, value : Json) -> Unit raise {
  write(path, value.stringify(indent=2) + "\n")
}

///|
pub fn digest(input : String) -> String {
  let hash = call(builtin("crypto"), "createHash", [js("sha256")])
  invoke(hash, "update", [js(input)])
  call(hash, "digest", [js("hex")]).to_string()
}

///|
pub fn matches(input : String, pattern : String, flags~ : String = "") -> Bool {
  let re : @js.Value = @js.globalThis.new_with_string("RegExp", [
    js(pattern),
    js(flags),
  ])
  call(re, "test", [js(input)]).cast()
}

///|
pub fn args() -> Array[String] {
  @env.args()[2:].to_owned()
}

///|
pub fn exit_code(code : Int32) -> Unit {
  global("process").set_with_string("exitCode", code)
}

///|
pub fn error(err : Error) -> String {
  match err {
    Failure(msg) =>
      match msg.split_once(" FAILED: ") {
        Some((_, reason)) => reason.to_owned()
        None => msg
      }
    _ => err.to_string()
  }
}

///|
pub fn reject(err : Error) -> Unit {
  invoke(global("console"), "error", [js(error(err))])
  exit_code(1)
}
