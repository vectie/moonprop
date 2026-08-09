#!/bin/sh
set -eu

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
book_root=$(CDPATH= cd -- "$tool_dir/../.." && pwd)
command=${1:-status}
postgres_root=${MOONPROP_POSTGRES_ROOT:-/opt/homebrew/opt/postgresql@17}
postgres_bin="$postgres_root/bin"
runtime_root=${MOONPROP_POSTGRES_RUNTIME_DIR:-"$book_root/.tmp/moonbook-db"}
data_root="$runtime_root/data"
socket_root="$runtime_root/socket"
postgres_log="$runtime_root/postgres.log"
postgres_port=${MOONPROP_POSTGRES_PORT:-15432}
database_name=${MOONPROP_POSTGRES_DATABASE:-moonprop}
configured_database_url=${MOONPROP_DATABASE_URL:-}
database_url=${configured_database_url:-"postgresql://127.0.0.1:$postgres_port/$database_name"}

die() {
  echo "moonbook-db: $*" >&2
  exit 1
}

require_postgres() {
  [ -x "$postgres_bin/postgres" ] ||
    die "PostgreSQL 17 is required at $postgres_root (override with MOONPROP_POSTGRES_ROOT)"
}

ready() {
  "$postgres_bin/pg_isready" -q -h 127.0.0.1 -p "$postgres_port" -d postgres
}

start_database() {
  require_postgres
  mkdir -p "$runtime_root" "$socket_root"
  if ready; then
    echo reused
  else
    if [ ! -f "$data_root/PG_VERSION" ]; then
      "$postgres_bin/initdb" -D "$data_root" --encoding=UTF8 --locale=C \
        --auth-local=trust --auth-host=trust >"$runtime_root/initdb.log"
    fi
    "$postgres_bin/pg_ctl" -D "$data_root" -l "$postgres_log" \
      -o "-h 127.0.0.1 -p $postgres_port -k $socket_root" -w start >/dev/null
    echo started
  fi
  if ! "$postgres_bin/psql" -qAt -h 127.0.0.1 -p "$postgres_port" -d postgres \
    -c "SELECT 1 FROM pg_database WHERE datname = '$database_name'" | grep -q 1; then
    "$postgres_bin/createdb" -h 127.0.0.1 -p "$postgres_port" "$database_name"
  fi
}

case "$postgres_port" in
  ''|*[!0-9]*) die "PostgreSQL port must be numeric" ;;
esac
[ "$postgres_port" -ge 1 ] && [ "$postgres_port" -le 65535 ] ||
  die "PostgreSQL port must be between 1 and 65535"
case "$database_name" in
  ''|*[!A-Za-z0-9_]*) die "PostgreSQL database name must use letters, digits, or underscore" ;;
esac

export MOONPROP_DATABASE_URL="$database_url"
case "$command" in
  start)
    if [ -n "$configured_database_url" ]; then
      echo external
    else
      start_database
    fi
    ;;
  stop)
    if [ -z "$configured_database_url" ]; then
      require_postgres
      if [ -f "$data_root/PG_VERSION" ] && "$postgres_bin/pg_ctl" -D "$data_root" status >/dev/null 2>&1; then
        "$postgres_bin/pg_ctl" -D "$data_root" -m fast -w stop >/dev/null
      fi
    fi
    ;;
  status)
    if [ -z "$configured_database_url" ]; then
      require_postgres
      ready
    fi
    node "$tool_dir/index.mjs" status
    ;;
  migrate)
    node "$tool_dir/index.mjs" migrate
    ;;
  sync)
    node "$tool_dir/index.mjs" sync
    ;;
  query-properties)
    shift
    node "$tool_dir/index.mjs" query-properties "$@"
    ;;
  query-water)
    shift
    node "$tool_dir/index.mjs" query-water "$@"
    ;;
  query-resale)
    shift
    node "$tool_dir/index.mjs" query-resale "$@"
    ;;
  bootstrap)
    if [ -z "$configured_database_url" ]; then
      start_database
    fi
    node "$tool_dir/index.mjs" sync
    ;;
  check)
    node --check "$tool_dir/client.mjs"
    node --check "$tool_dir/query.mjs"
    node --check "$tool_dir/index.mjs"
    node --test "$tool_dir/index.test.mjs"
    ;;
  url)
    echo "$database_url"
    ;;
  *)
    echo "usage: tools/moonbook-db/run.sh {start|stop|status|migrate|sync|query-properties <text>|query-water <text>|query-resale <text>|bootstrap|check|url}" >&2
    exit 2
    ;;
esac
