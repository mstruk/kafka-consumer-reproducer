#!/bin/bash

export KAFKA_BOOTSTRAP="${KAFKA_BOOTSTRAP:-kafka-kafka-bootstrap:9094}"
export TOPIC="${TOPIC:-my-source-events}"

export GROUP_ID="${GROUP_ID:-event-processor-group}"
export CLIENT_ID="${CLIENT_ID:-kafka-client}"
export CLIENT_SECRET="${CLIENT_SECRET:-kafka-client-secret}"

export KEYCLOAK_URL="${KEYCLOAK_URL:-http://keycloak:8080}"
export REALM_NAME="${REALM_NAME:-kafka}"
export TOKEN_ENDPOINT="${KEYCLOAK_URL}/realms/${REALM_NAME}/protocol/openid-connect/token"
export JAVA_DEBUG="${JAVA_DEBUG:-false}"
export JAVA_DEBUG_PORT="${JAVA_DEBUG_PORT:-*:5005}"

cat kubernetes/cli-consumer.yaml | envsubst | kubectl -n $NAMESPACE  create -f -