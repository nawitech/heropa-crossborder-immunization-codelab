#!/bin/sh
# On a local lab the sign-in address is http://localhost, which inside this
# container means the container itself. When LOCAL_BRIDGE_PORT is set, forward
# that port to nginx so the gateway reaches Keycloak through the same address
# the browser uses. It is not set on Heropa, where the address is a real name.
if [ -n "$LOCAL_BRIDGE_PORT" ]; then
    socat "TCP-LISTEN:$LOCAL_BRIDGE_PORT,fork,reuseaddr" TCP:nginx:80 &
fi
exec java -Dloader.path=/app/plugins -jar /app/fhir-gateway.jar --server.port=8080
