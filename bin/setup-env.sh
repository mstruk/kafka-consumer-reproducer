#!/bin/bash

# Docker Compose configuration
export COMPOSE_PROJECT_NAME=kafka-reproducer

# Java debugging
export JAVA_DEBUG=true
export JAVA_DEBUG_PORT=*:5005

# Kafka configuration
export KAFKA_BOOTSTRAP=kafka:9094
export TOPIC=my-source-events
export GROUP_ID=event-processor-group

# OAuth configuration
export CLIENT_ID=kafka-client
export CLIENT_SECRET=kafka-client-secret
export KEYCLOAK_URL=http://keycloak:8080
export REALM_NAME=kafka
export TOKEN_ENDPOINT="${KEYCLOAK_URL}/realms/${REALM_NAME}/protocol/openid-connect/token"
