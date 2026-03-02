#!/bin/bash

if [ "$2" == "" ]; then
  echo "Usage: $0 <CONTAINER_NAME> <LOCAL_PORT>"
  echo
  echo "Example:"
  echo "  $0 kafka-consumer-1 5005"
  echo
  echo "This will forward localhost:5005 to the container's port 5005"
  exit 1
fi

CONTAINER_NAME=$1
LOCAL_PORT=$2
CONTAINER_PORT=5005


TARGET_IP=$(bin/list-container-ips.sh | grep $CONTAINER_NAME | awk '{print $3}')

docker run --rm -d \
  --name "${CONTAINER_NAME}-debug" \
  -p $LOCAL_PORT:$LOCAL_PORT \
  alpine sh -c "apk add --no-cache socat && socat TCP-LISTEN:$LOCAL_PORT,fork,reuseaddr TCP:$TARGET_IP:$CONTAINER_PORT"

echo
echo Direct your debugger to localhost:$LOCAL_PORT
echo