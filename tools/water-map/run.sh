#!/bin/sh
set -eu

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
book_root=$(CDPATH= cd -- "$tool_dir/../.." && pwd)
command=${1:-check}

cd "$book_root"
case "$command" in
  check)
    exec moon check --target js --warn-list +73
    ;;
  test)
    moon test --target js -v
    exec node --test "$book_root/tools/water-map/baidu-projection.test.mjs"
    ;;
  build)
    exec warren build
    ;;
  dev)
    exec warren dev
    ;;
  pet)
    exec "$book_root/tools/moonpet/run.sh" build
    ;;
  data)
    shift
    exec "$book_root/tools/water-data/run.sh" "$@"
    ;;
  *)
    echo "usage: tools/water-map/run.sh {check|test|build|dev|pet|data ...}" >&2
    exit 2
    ;;
esac
