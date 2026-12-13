#!/bin/sh
set -eu

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
book_root=$(CDPATH= cd -- "$tool_dir/../.." && pwd)
command=${1:-serve}
suite_parent=$(CDPATH= cd -- "$book_root/.." && pwd)
moongate_root=${MOONPROP_MOONGATE_ROOT:-"$suite_parent/moongate"}
moonclaw_root=${MOONPROP_MOONCLAW_ROOT:-"$suite_parent/moonclaw"}
moonbook_db="$book_root/tools/moonbook-db/run.sh"
moongate_port=${MOONPROP_MOONGATE_PORT:-15721}
moonclaw_port=${MOONPROP_MOONCLAW_GATEWAY_PORT:-18123}
moongate_model=${MOONPROP_MOONGATE_MODEL:-deepseek-v4-flash}
runtime_dir="$book_root/.tmp/moonpet"
moongate_pid=
moonclaw_pid=
postgres_started=

die() {
  echo "moonpet: $*" >&2
  exit 1
}

check_checkout() {
  label=$1
  root=$2
  [ -f "$root/moon.mod.json" ] || [ -f "$root/moon.mod" ] ||
    die "$label checkout is required at $root (override with MOONPROP_${label}_ROOT)"
}

http_ready() {
  node "$keeper_js" probe "${1%/health}" ""
}

wait_for_http() {
  label=$1
  url=$2
  pid=$3
  attempts=0
  while ! http_ready "$url"; do
    attempts=$((attempts + 1))
    if [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; then
      die "$label stopped during startup; see $runtime_dir/${label}.log"
    fi
    [ "$attempts" -lt 480 ] || die "$label did not become ready at $url"
    sleep 0.25
  done
}

wait_for_model() {
  attempts=0
  while ! node "$keeper_js" probe "http://127.0.0.1:$moongate_port" "$moongate_model"; do
    attempts=$((attempts + 1))
    if [ -n "$moongate_pid" ] && ! kill -0 "$moongate_pid" 2>/dev/null; then
      die "MoonGate stopped before publishing model $moongate_model; see $runtime_dir/MoonGate.log"
    fi
    [ "$attempts" -lt 120 ] ||
      die "MoonGate is running but model $moongate_model is not available on its OpenClaw route"
    sleep 0.25
  done
}

cleanup() {
  trap - EXIT INT TERM HUP
  [ -z "$moonclaw_pid" ] || kill "$moonclaw_pid" 2>/dev/null || true
  [ -z "$moongate_pid" ] || kill "$moongate_pid" 2>/dev/null || true
  [ -z "$moonclaw_pid" ] || wait "$moonclaw_pid" 2>/dev/null || true
  [ -z "$moongate_pid" ] || wait "$moongate_pid" 2>/dev/null || true
  [ -z "$postgres_started" ] || MOONPROP_DATABASE_URL= "$moonbook_db" stop 2>/dev/null || true
}

start_runtime() {
  check_checkout MOONGATE "$moongate_root"
  check_checkout MOONCLAW "$moonclaw_root"
  mkdir -p "$runtime_dir"
  trap cleanup EXIT INT TERM HUP

  database_state=$("$moonbook_db" start)
  [ "$database_state" != "started" ] || postgres_started=1
  export MOONPROP_DATABASE_URL=$("$moonbook_db" url)
  echo "PostgreSQL: $database_state MoonBook projection at $MOONPROP_DATABASE_URL"
  "$moonbook_db" sync >"$runtime_dir/PostgreSQL-sync.log"

  if http_ready "http://127.0.0.1:$moongate_port/health"; then
    echo "MoonGate: reusing http://127.0.0.1:$moongate_port"
  else
    echo "MoonGate: starting model route $moongate_model"
    (
      cd "$moongate_root"
      MOONSUITE_WORKSPACE_ROOT="$book_root" \
        moon run cmd/main -- start --port "$moongate_port" --model "$moongate_model"
    ) >"$runtime_dir/MoonGate.log" 2>&1 &
    moongate_pid=$!
    wait_for_http MoonGate "http://127.0.0.1:$moongate_port/health" "$moongate_pid"
  fi
  wait_for_model

  if http_ready "http://127.0.0.1:$moonclaw_port/health"; then
    echo "MoonClaw: reusing http://127.0.0.1:$moonclaw_port"
  else
    echo "MoonClaw: starting read-only Cowork gateway"
    (
      cd "$moonclaw_root"
      MOONSUITE_WORKSPACE_ROOT="$book_root" \
        moon run cmd/main -- gateway start --home "$book_root" --cwd "$book_root" --port "$moonclaw_port"
    ) >"$runtime_dir/MoonClaw.log" 2>&1 &
    moonclaw_pid=$!
    wait_for_http MoonClaw "http://127.0.0.1:$moonclaw_port/health" "$moonclaw_pid"
  fi

  export MOONPROP_MOONGATE_URL="http://127.0.0.1:$moongate_port"
  export MOONPROP_MOONGATE_MODEL="$moongate_model"
  export MOONPROP_MOONCLAW_GATEWAY_URL="http://127.0.0.1:$moonclaw_port"
  echo "Runtime ready: PostgreSQL -> MoonGate -> MoonClaw -> MoonBook keeper"
}

cd "$book_root"
keeper_js="$book_root/_build/js/release/build/tools/keeper/keeper.js"
case "$command" in
  check)
    exec "$moonbook_db" check
    ;;
  live-eval)
    exec moon run tools/keeper -- live-eval
    ;;
  serve)
    if [ ! -f "$book_root/dist/index.html" ]; then
      echo "dist/index.html is missing; run tools/moonpet/run.sh build first" >&2
      exit 1
    fi
    moon build tools/keeper --target js --release
    start_runtime
    node "$keeper_js" serve
    ;;
  build)
    "$book_root/tools/water-map/run.sh" build
    moon build tools/keeper --target js --release
    start_runtime
    node "$keeper_js" serve
    ;;
  *)
    echo "usage: tools/moonpet/run.sh {check|serve|build|live-eval}" >&2
    exit 2
    ;;
esac
