#!/bin/bash

#
# Tested on macOS with Podman Desktop
#

if [ $# -eq 0 ] ; then
  echo "Usage: $0 <pid>"
  echo
  echo "This script returns docker container name for a PID. Use 'ps' or 'top' on the Docker host (local or 'docker machine ssh')"
  exit 1
fi

PID=$1

ACTUAL_PID=$(docker machine ssh "ps -ef --forest | grep $PID | awk -v id=$PID -e '\$2 == id {print \$3}'")
if [ "$ACTUAL_PID" == "" ]; then
  ACTUAL_PID=$PID
fi

# Find the container ID from the PID
for CID in $(docker ps -q 2>/dev/null); do
  if [ "$(docker inspect -f '{{.State.Pid}}' $CID 2>/dev/null)" -eq "$ACTUAL_PID" ]; then
    CONTAINER_NAME=$(docker inspect --format='{{.Name}}' $CID | sed 's/^\///')
    echo "$CONTAINER_NAME"
    exit 0
  fi
done

echo "No container found for PID $PID"
