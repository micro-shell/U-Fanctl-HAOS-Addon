#!/bin/sh
set -eu
# Deliberately do not create or expose any I2C device.
# The checked source must retain ALLOW_HARDWARE_WRITES = false.
if [ -z "${UFANCTL_API_TOKEN:-}" ]; then
  echo "Refusing to start: UFANCTL_API_TOKEN missing" >&2
  exit 1
fi
mkdir -p /run/u-fanctl
exec /usr/local/bin/u-fanctl --config /data/config.json --socket /run/u-fanctl/app.sock
