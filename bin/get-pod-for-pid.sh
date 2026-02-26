#!/bin/bash

if [ $# -eq 0 ] ; then
  echo "Usage: $0 <pid>"
  exit 1
fi

PID=$1
docker exec kind-control-plane bash -c "crictl inspect \$(cat /proc/$PID/cgroup | grep 'cri-containerd' | head -n 1 | sed -E 's/.*cri-containerd-(.*).scope/\1/')" | jq -r '.status.labels["io.kubernetes.pod.name"]'
