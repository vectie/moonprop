///|
fn[T] web(value : T) -> @js.Value {
  @js.Value::cast_from(value)
}

///|
fn global(key : String) -> @js.Value {
  @js.globalThis.get_with_string(key)
}

///|
fn prop(value : @js.Value, key : String) -> @js.Value {
  value.get_with_string(key)
}

///|
fn defined(value : @js.Value) -> Bool {
  !value.is_undefined() && !value.is_null()
}

///|
fn call(
  obj : @js.Value,
  name : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  obj.apply_with_string(name, args)
}

///|
fn invoke(obj : @js.Value, name : String, args : FixedArray[@js.Value]) -> Unit {
  ignore(call(obj, name, args))
}

///|
fn options(value : Json) -> @js.Value {
  try! @js.Value::from_json(value)
}

///|
fn element(id : String) -> @js.Value {
  call(global("document"), "getElementById", [web(id)])
}

///|
fn event(target : @js.Value, name : String, fn_ : (@js.Value) -> Unit) -> Unit {
  invoke(target, "addEventListener", [web(name), web(fn_)])
}

///|
fn css_toggle(el : @js.Value, name : String, active : Bool) -> Unit {
  invoke(prop(el, "classList"), "toggle", [web(name), web(active)])
}

///|
fn reduced_motion() -> Bool {
  defined(global("matchMedia")) &&
  prop(
    call(@js.globalThis, "matchMedia", [web("(prefers-reduced-motion: reduce)")]),
    "matches",
  ).cast()
}

///|
fn later(delay : Int32, run : () -> Unit) -> Unit {
  invoke(@js.globalThis, "setTimeout", [web(run), web(delay)])
}
