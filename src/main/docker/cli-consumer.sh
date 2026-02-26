#!/bin/sh
set -x
echo "Starting consumer..."
echo
echo "KAFKA_BOOTSTRAP: $KAFKA_BOOTSTRAP"
echo "TOPIC: $TOPIC"
echo "GROUP_ID: $GROUP_ID"
echo "TOKEN_ENDPOINT: $TOKEN_ENDPOINT"
echo "CLIENT_ID: $CLIENT_ID"
echo "CLIENT_SECRET: $CLIENT_SECRET"
echo "JAVA_DEBUG: $JAVA_DEBUG"

if [ "$JAVA_DEBUG" = "true" ]; then
    JAVA_DEBUG_PORT="${JAVA_DEBUG_PORT:-*:5005}"
    JAVA_OPTS="-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=$JAVA_DEBUG_PORT"

    echo "JAVA_DEBUG_PORT: $JAVA_DEBUG_PORT"
    echo "JAVA_OPTS: $JAVA_OPTS"

fi

java $JAVA_OPTS -cp "/deployments:/deployments/*" io.strimzi.examples.consumer.GenericExampleConsumer

