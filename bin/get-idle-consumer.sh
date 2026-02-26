#!/bin/bash

NON_IDLE_IP=$(bin/get-group-info.sh | grep '/'| sed -n -E 's#.*/([^ ]+).*#\1#p')

if [ "$NON_IDLE_IP" == "" ]; then
    echo "No active consumer"
    exit 1
fi

IDLE_CONSUMERS=$(bin/list-pods.sh | grep "cli-consumer-" | grep -v "$NON_IDLE_IP" | awk '{print $1}')
echo "$IDLE_CONSUMERS"