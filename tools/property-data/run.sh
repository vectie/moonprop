#!/bin/sh
set -eu

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "${1:-}" = "enrich-locations" ]; then
  shift
  exec node "$tool_dir/enrich-locations.mjs" "$@"
fi
exec node "$tool_dir/index.mjs" "$@"
