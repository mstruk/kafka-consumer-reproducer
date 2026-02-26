#!/bin/bash

if [ $# -eq 0 ] ; then
    echo "Usage: $0 <number of replicas>"
    exit 1
fi

kubectl -n $NAMESPACE scale deployment cli-consumer --replicas=$1
