#!/bin/bash
set -euo pipefail
/usr/local/bin/u-fanctl --config /data/config.json --socket /run/u-fanctl/app.sock &
rust_pid=$!
nginx -c /run/u-fanctl/nginx.conf -g 'daemon off;' &
proxy_pid=$!
shutdown() {
  trap - TERM INT
  kill -TERM "$rust_pid" "$proxy_pid" 2>/dev/null || true
  wait "$rust_pid" 2>/dev/null || true
  wait "$proxy_pid" 2>/dev/null || true
}
trap 'shutdown; exit 0' TERM INT
wait -n "$rust_pid" "$proxy_pid" || true
shutdown
exit 1
