///|
fn[T] js(value : T) -> @js.Value {
  @js.Value::cast_from(value)
}

///|
fn call(
  node : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  node.apply_with_string(key, args)
}

///|
fn each(selector : String, run : (@js.Value) -> Unit) -> Unit {
  let doc : @js.Value = @js.globalThis.get_with_string("document")
  let nodes = call(doc, "querySelectorAll", [js(selector)])
  ignore(call(nodes, "forEach", [js(run)]))
}

///|
fn reveal(node : @js.Value) -> Unit {
  ignore(call(node.get_with_string("classList"), "add", [js("is-visible")]))
}

///|
fn main {
  let reduced : Bool = call(@js.globalThis, "matchMedia", [
    js("(prefers-reduced-motion: reduce)"),
  ]).get_with_string("matches")
  let observer_type : @js.Value = @js.globalThis.get_with_string(
    "IntersectionObserver",
  )
  if !reduced && !observer_type.is_undefined() {
    let callback = (entries : FixedArray[@js.Value], observer : @js.Value) => {
      for entry in entries {
        if entry.get_with_string("isIntersecting") {
          let target : @js.Value = entry.get_with_string("target")
          reveal(target)
          ignore(call(observer, "unobserve", [target]))
        }
      }
    }
    let observer : @js.Value = observer_type.new([
      js(callback),
      try! @js.Value::from_json({ "threshold": 0.16 }),
    ])
    each(".reveal", node => ignore(call(observer, "observe", [node])))
  } else {
    each(".reveal", reveal)
  }
  if !reduced {
    each(".tilt", node => {
      let style : @js.Value = node.get_with_string("style")
      let pointer_move = (e : @js.Value) => {
        let rect = call(node, "getBoundingClientRect", [])
        fn angle(
          key : String,
          start : String,
          extent : String,
          factor : Double,
        ) -> String {
          let position : Double = e.get_with_string(key)
          let delta = (position - rect.get_with_string(start)) /
            rect.get_with_string(extent) -
            0.5
          call(js(delta * factor), "toFixed", [js(2)]).to_string()
        }
        let x = angle("clientY", "top", "height", -5)
        let y = angle("clientX", "left", "width", 7)
        style.set_with_string(
          "transform",
          "perspective(1200px) rotateX(\{x}deg) rotateY(\{y}deg) translateY(-2px)",
        )
      }
      ignore(
        call(node, "addEventListener", [js("pointermove"), js(pointer_move)]),
      )
      ignore(
        call(node, "addEventListener", [
          js("pointerleave"),
          js(() => style.set_with_string("transform", "")),
        ]),
      )
    })
  }
}
