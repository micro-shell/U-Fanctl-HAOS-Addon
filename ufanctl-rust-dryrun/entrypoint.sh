#!/bin/sh
set -eu
umask 077

TOKEN_FILE=/data/api-token
RUN_DIR=/run/u-fanctl
SOCKET="$RUN_DIR/app.sock"

fail() { echo "U-Fanctl startup failed: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] || fail "initialization requires container root to prepare private data volume"
[ -d /data ] && [ ! -L /data ] || fail "unsafe /data directory"
[ -d "$RUN_DIR" ] && [ ! -L "$RUN_DIR" ] || fail "unsafe runtime directory"

# /data is the Supervisor-provided private add-on volume. Never touch host device permissions.
chown 10001:10001 /data "$RUN_DIR" || fail "cannot assign private directory ownership"
chmod 0700 /data "$RUN_DIR" || fail "cannot restrict private directory permissions"

if [ -L "$TOKEN_FILE" ]; then fail "token path is a symlink"; fi
if [ ! -e "$TOKEN_FILE" ]; then
  tmp=$(mktemp /data/.api-token.XXXXXXXX) || fail "cannot create token temp file"
  trap 'rm -f "$tmp"' EXIT HUP INT TERM
  openssl rand -hex 32 > "$tmp" || fail "secure random generation failed"
  chmod 0600 "$tmp"
  chown 10001:10001 "$tmp"
  # No second writer is expected: Supervisor starts one instance per app.
  [ ! -e "$TOKEN_FILE" ] && [ ! -L "$TOKEN_FILE" ] || fail "token appeared during initialization"
  mv -n "$tmp" "$TOKEN_FILE" || fail "token persistence failed"
  trap - EXIT HUP INT TERM
fi
[ -f "$TOKEN_FILE" ] && [ ! -L "$TOKEN_FILE" ] || fail "token must be a regular file"
[ "$(stat -c %u "$TOKEN_FILE")" = 10001 ] || fail "token owner mismatch"
[ "$(stat -c %a "$TOKEN_FILE")" = 600 ] || fail "token permissions must be 0600"
TOKEN=$(cat "$TOKEN_FILE") || fail "cannot read token"
case "$TOKEN" in *[!0-9a-f]*|'') fail "token is invalid" ;; esac
[ "${#TOKEN}" -eq 64 ] || fail "token must be 64 hexadecimal characters"
export UFANCTL_API_TOKEN="$TOKEN"
unset TOKEN

# The service must never delete or replace an unknown socket path.
[ ! -e "$SOCKET" ] && [ ! -L "$SOCKET" ] || fail "socket path already exists; inspect before restart"
if [ -e /data/config.json ] || [ -L /data/config.json ]; then
  [ -f /data/config.json ] && [ ! -L /data/config.json ] || fail "unsafe config file"
  chown 10001:10001 /data/config.json || fail "cannot assign config ownership"
  chmod 0600 /data/config.json || fail "cannot restrict config permissions"
fi

echo "U-Fanctl Rust dry-run starting as uid 10001; token persisted (not displayed); no I2C device mapped"
exec gosu fanctl:fanctl /usr/local/bin/u-fanctl --config /data/config.json --socket "$SOCKET"
