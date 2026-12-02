#!/bin/sh
# Start a minimal anonymous TLS MQTT broker for the Tibber Pulse bridge.
set -e
CERTDIR=/share/tibber_broker
CONF=/tmp/tibber_broker.conf

if [ ! -f "$CERTDIR/server.pem" ] || [ ! -f "$CERTDIR/server.key" ] || [ ! -f "$CERTDIR/ca.pem" ]; then
  echo "[tibber-broker] Missing certificates in $CERTDIR (need ca.pem, server.pem, server.key)."
  echo "[tibber-broker] Generate them with tools/setup-local-broker.sh and restart this add-on."
  # keep container alive so the user can read the log
  while true; do sleep 3600; done
fi

cat > "$CONF" <<CONF
per_listener_settings false
persistence false
log_dest stdout
listener 8885
cafile $CERTDIR/ca.pem
certfile $CERTDIR/server.pem
keyfile $CERTDIR/server.key
require_certificate false
allow_anonymous true
CONF

echo "[tibber-broker] starting anonymous TLS broker on :8885"
exec mosquitto -c "$CONF"
