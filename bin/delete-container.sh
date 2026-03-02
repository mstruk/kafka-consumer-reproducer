#!/bin/bash

if [ $# -eq 0 ] ; then
    echo "Usage: $0 <container_name>"
    echo
    echo "Example:"
    echo "  $0 kafka-consumer-1"
    exit 1
fi

echo "Stopping and removing container: $1"
docker stop $1
docker rm $1