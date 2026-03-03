#!/bin/bash

#
# This script only expects one assigned (non-idle) consumer
#

NON_IDLE_IP=$(bin/get-group-info.sh | grep '/'| sed -n -E 's#.*/([^ ]+).*#\1#p')

if [ "$NON_IDLE_IP" == "" ]; then
    echo "No active consumer"
    exit 1
fi

for CONSUMER in $(docker-compose ps --format "{{.Name}}" consumer 2>/dev/null); do
    IP=$(docker inspect "$CONSUMER" | grep IPAddress | grep -v Gateway | grep -v null | awk '{print $2}' | tr -d '",' | grep -v "^$")
    if [ "$IP" != "$NON_IDLE_IP" ]; then
        echo "$CONSUMER"
    fi
done
