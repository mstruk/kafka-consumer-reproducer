#!/bin/bash

if [ $# -eq 0 ] ; then
    echo "Usage: $0 <pod name>"
    exit 1
fi

kubectl -n $NAMESPACE delete pod $1