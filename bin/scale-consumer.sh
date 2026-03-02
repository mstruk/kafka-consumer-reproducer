#!/bin/bash

if [ $# -eq 0 ] ; then
    echo "Usage: $0 <number of replicas>"
    exit 1
fi

echo
echo "Scaling consumer to $1 replicas..."
docker-compose up -d --scale consumer=$1 consumer

echo
echo "Current consumer instances:"
docker-compose ps consumer
