#!/bin/sh
set -eu
umask 077
TOKEN_FILE=/data/api-token
RUN_DIR=/run/u-fanctl
SOCKET="$RUN_DIR/app.sock"
fail() { echo "U-Fanctl startup failed: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] || fail "container root required for private volume setup"
[ -d /data ] && [ ! -L /data ] || fail "unsafe data directory"
[ -d "$RUN_DIR" ] && [ ! -L "$RUN_DIR" ] || fail "unsafe runtime directory"
chown 10001:10001 /data "$RUN_DIR" || fail "directory ownership"
chmod 0700 /data "$RUN_DIR" || fail "directory permissions"
[ ! -L "$TOKEN_FILE" ] || fail "token symlink"
if [ ! -e "$TOKEN_FILE" ]; then
  tmp=$(mktemp /data/.api-token.XXXXXXXX) || fail "token temporary file"
  trap 'rm -f "$tmp"' EXIT HUP INT TERM
  openssl rand -hex 32 > "$tmp" || fail "random generation"
  chmod 0600 "$tmp"
  chown 10001:10001 "$tmp"
  [ ! -e "$TOKEN_FILE" ] && [ ! -L "$TOKEN_FILE" ] || fail "token collision"
  mv -n "$tmp" "$TOKEN_FILE" || fail "token move"
  trap - EXIT HUP INT TERM
fi
[ -f "$TOKEN_FILE" ] && [ ! -L "$TOKEN_FILE" ] || fail "invalid token file"
[ "$(stat -c %u "$TOKEN_FILE")" = 10001 ] || fail "token owner"
[ "$(stat -c %a "$TOKEN_FILE")" = 600 ] || fail "token mode"
TOKEN=$(cat "$TOKEN_FILE") || fail "token read"
case "$TOKEN" in *[!0-9a-f]*|'') fail "token characters" ;; esac
[ "${#TOKEN}" -eq 64 ] || fail "token length"
export UFANCTL_API_TOKEN="$TOKEN"
unset TOKEN
[ ! -e "$SOCKET" ] && [ ! -L "$SOCKET" ] || fail "socket path exists"
if [ -e /data/config.json ] || [ -L /data/config.json ]; then
  [ -f /data/config.json ] && [ ! -L /data/config.json ] || fail "invalid config"
  chown 10001:10001 /data/config.json
  chmod 0600 /data/config.json
fi
sed "s/__TOKEN__/$UFANCTL_API_TOKEN/g" /etc/u-fanctl/nginx.conf.template > "$RUN_DIR/nginx.conf" || fail "nginx config"
chown 10001:10001 "$RUN_DIR/nginx.conf"
chmod 0600 "$RUN_DIR/nginx.conf"
mkdir -p "$RUN_DIR/client_body" "$RUN_DIR/proxy" "$RUN_DIR/fastcgi" "$RUN_DIR/uwsgi" "$RUN_DIR/scgi"
chown 10001:10001 "$RUN_DIR/client_body" "$RUN_DIR/proxy" "$RUN_DIR/fastcgi" "$RUN_DIR/uwsgi" "$RUN_DIR/scgi"
echo "U-Fanctl read-only Ingress dry-run starting; no I2C hardware mapped"
exec gosu fanctl:fanctl /usr/local/bin/start-services.sh
