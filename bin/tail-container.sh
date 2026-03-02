#!/bin/bash

if [ $# -eq 0 ] ; then
    echo "Usage: $0 <container_name_or_service>"
    echo
    echo "Examples:"
    echo "  $0 kafka-consumer-1"
    echo "  $0 kafka-consumer-2"
    echo "  $0 kafka-broker"
    echo "  $0 kafka-keycloak"
    exit 1
fi

docker logs -f $1