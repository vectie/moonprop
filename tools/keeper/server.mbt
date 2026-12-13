///|
fn respond(
  response : @js.Value,
  status : Int32,
  headers : Json,
  text : String,
) -> Unit {
  @rt.invoke(response, "writeHead", [@rt.js(status), @rt.options(headers)])
  @rt.invoke(response, "end", [@rt.js(text)])
}

///|
fn send(response : @js.Value, status : Int32, packet : Json) -> Unit {
  let body = packet.stringify()
  let length : Int32 = @rt.call(@rt.global("Buffer"), "byteLength", [
    @rt.js(body),
  ]).cast()
  respond(
    response,
    status,
    {
      "Content-Type": "application/json; charset=utf-8",
      "Content-Length": length,
      "Cache-Control": "no-store",
    },
    body,
  )
}

///|
fn content_type(extension : String) -> String {
  match extension {
    ".html" => "text/html; charset=utf-8"
    ".js" => "text/javascript; charset=utf-8"
    ".css" => "text/css; charset=utf-8"
    ".json" => "application/json; charset=utf-8"
    ".svg" => "image/svg+xml"
    ".png" => "image/png"
    ".woff2" => "font/woff2"
    _ => "application/octet-stream"
  }
}

///|
fn serve_asset(path : String, response : @js.Value) -> Unit {
  let decoded = @rt.checked(@js.globalThis, "decodeURIComponent", [@rt.js(path)]).to_string() catch {
    _ => {
      respond(response, 400, {}, "Bad request")
      return
    }
  }
  let paths = @rt.builtin("path")
  let fs = @rt.builtin("fs")
  let root = @rt.call(paths, "resolve", [@rt.js("dist")]).to_string()
  let relative = if decoded == "/" {
    "index.html"
  } else {
    decoded.trim_start(chars="/").to_owned()
  }
  let file = @rt.call(paths, "resolve", [@rt.js(root), @rt.js(relative)]).to_string()
  let prefix = root + @rt.prop(paths, "sep").to_string()
  if !file.has_prefix(prefix) {
    respond(response, 403, {}, "Forbidden")
    return
  }
  try {
    let real = @rt.checked(fs, "realpathSync", [@rt.js(file)]).to_string()
    guard real.has_prefix(prefix) else {
      respond(response, 403, {}, "Forbidden")
      return
    }
    let info = @rt.checked(fs, "statSync", [@rt.js(real)])
    guard @rt.call(info, "isFile", []).cast() else { fail("not a file") }
    let extension = @rt.call(paths, "extname", [@rt.js(file)]).to_string()
    let cache = if extension == ".html" {
      "no-cache"
    } else {
      "public, max-age=60"
    }
    let size : Double = info.get_with_string("size")
    let stream = @rt.checked(fs, "createReadStream", [@rt.js(real)])
    @rt.invoke(stream, "on", [
      @rt.js("error"),
      @rt.js(() => @rt.invoke(response, "destroy", [])),
    ])
    @rt.invoke(response, "writeHead", [
      @rt.js(200),
      @rt.options({
        "Content-Type": content_type(extension),
        "Content-Length": size,
        "Cache-Control": cache,
      }),
    ])
    @rt.invoke(stream, "pipe", [response])
  } catch {
    _ =>
      respond(
        response,
        404,
        { "Content-Type": "text/plain; charset=utf-8" },
        "Not found",
      )
  }
}

///|
async fn body_json(request : @js.Value) -> Json {
  @rt.invoke(request, "setEncoding", [@rt.js("utf8")])
  let collect = (resolve : (String) -> Unit, reject : (String) -> Unit) => {
    let text = StringBuilder()
    let mut size = 0
    let chunk = (s : String) => {
      if size > 16384 {
        return
      }
      let bytes : Int32 = @rt.call(@rt.global("Buffer"), "byteLength", [
        @rt.js(s),
      ]).cast()
      size += bytes
      if size <= 16384 {
        text.write_string(s)
      }
    }
    @rt.invoke(request, "on", [@rt.js("data"), @rt.js(chunk)])
    @rt.invoke(request, "once", [
      @rt.js("end"),
      @rt.js(() => {
        resolve(if size > 16384 { "" } else { " " + text.to_string() })
      }),
    ])
    @rt.invoke(request, "once", [
      @rt.js("error"),
      @rt.js(() => reject("Invalid JSON request")),
    ])
  }
  let promise : @js.Promise[String] = @js.globalThis.new_with_string(
    "Promise",
    [@rt.js(collect)],
  )
  let body = promise.wait()
  guard !body.is_empty() else { fail("request body is too large") }
  @json.parse(body, reject_duplicate_keys=true) catch {
    _ => fail("Invalid JSON request")
  }
}

///|
fn local_origin(host : String, origin : String, port : Int32) -> Bool {
  (
    host.to_lower() == "127.0.0.1:\{port}" ||
    host.to_lower() == "localhost:\{port}"
  ) &&
  (origin.is_empty() || origin == "http://" + host)
}

///|
async fn handle(
  request : @js.Value,
  response : @js.Value,
  port : Int32,
) -> Unit {
  let headers = @rt.prop(request, "headers")
  let host = @rt.prop(headers, "host").to_string()
  let source = @rt.prop(headers, "origin")
  let origin = if source.is_undefined() { "" } else { source.to_string() }
  guard local_origin(host, origin, port) else {
    send(response, 403, {
      "ok": false,
      "error": "localhost same-origin request required",
    })
    return
  }
  let url : @js.Value = @js.Error_::wrap(() => {
    @js.globalThis.new_with_string("URL", [
      @rt.prop(request, "url"),
      @rt.js("http://" + host),
    ])
  })
  let path = @rt.prop(url, "pathname").to_string()
  let verb = @rt.prop(request, "method").to_string()
  if path == "/health" && verb == "GET" {
    let (assistant, knowledge) = readiness()
    let ok = assistant && knowledge
    send(response, if ok { 200 } else { 503 }, {
      "ok": ok,
      "service": "moonprop-moonpet",
      "dependencies": {
        "assistant": { "ok": assistant },
        "knowledge": { "ok": knowledge },
      },
    })
  } else if path == "/api/agent/chat" {
    guard verb == "POST" else {
      send(response, 405, { "ok": false, "error": "POST required" })
      return
    }
    try {
      let reply = answer(body_json(request))
      send(response, 200, { "ok": true, "reply": sanitize(reply) })
    } catch {
      err => {
        let detail = @rt.error(err)
        let status = if @rt.matches(detail, "required|too long|too large|JSON") {
          400
        } else if detail.contains("took longer than") {
          504
        } else {
          503
        }
        let safe = sanitize(detail)
        let message = if safe.is_empty() {
          "The keeper could not answer this request."
        } else {
          safe
        }
        send(response, status, { "ok": false, "error": message })
      }
    }
  } else if verb == "GET" || verb == "HEAD" {
    serve_asset(path, response)
  } else {
    respond(response, 405, {}, "Method not allowed")
  }
}

///|
fn serve(port : Int32) -> Unit {
  let handler = (request : @js.Value, response : @js.Value) => {
    ignore(
      @js.Promise::from_async(() => {
        handle(request, response, port) catch {
          _ =>
            send(response, 500, {
              "ok": false,
              "error": "The keeper could not answer this request.",
            })
        }
      }),
    )
  }
  let server = @rt.call(@rt.builtin("http"), "createServer", [@rt.js(handler)])
  let announce = () => {
    println("MoonProp with 小爪 is ready at http://127.0.0.1:\{port}")
    println(
      "Runtime: PostgreSQL MoonBook projection -> MoonGate " +
      gateway(true) +
      " (" +
      model_name() +
      ") -> MoonClaw " +
      gateway(false),
    )
  }
  @rt.invoke(server, "listen", [
    @rt.js(port),
    @rt.js("127.0.0.1"),
    @rt.js(announce),
  ])
}
