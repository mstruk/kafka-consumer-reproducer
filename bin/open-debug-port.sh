#!/bin/bash

if [ "$3" == "" ]; then
  echo "Usage: $0 <POD_NAME> <LOCAL_PORT> <POD_PORT>"
  exit 1
fi

POD_NAME=$1
LOCAL_PORT=$2
POD_PORT=$3

echo
echo "* Expose debug port    ($LOCAL_PORT -> $POD_NAME:$POD_PORT)"
PID=$(ps aux | grep port-forward | grep $LOCAL_PORT:$POD_PORT | awk '{print $2}')
if [ "$PID" != "" ]; then
  kill $PID
fi

kubectl -n $NAMESPACE port-forward pod/$POD_NAME $LOCAL_PORT:$POD_PORT 2>&1 > /tmp/kube_port_forward_${LOCAL_PORT}.log &

PID=$(ps aux | grep port-forward | grep $LOCAL_PORT:$POD_PORT | awk '{print $2}')

if [ "$PID" == "" ]; then
  echo "ERROR: Failed to start port-forward"
  exit 1
fi

echo
echo "Remove the port-forward using:"
echo "  kill $PID"
echo
echo "See the log using:"
echo "  tail -f /tmp/kube_port_forward_${LOCAL_PORT}.log"

tail -f /tmp/kube_port_forward_${LOCAL_PORT}.log