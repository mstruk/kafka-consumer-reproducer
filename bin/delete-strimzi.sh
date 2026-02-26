#!/bin/bash

if [[ "$STRIMZI_VERSION" == "" ]]; then
  STRIMZI_VERSION=0.48.0
fi

curl -L https://github.com/strimzi/strimzi-kafka-operator/releases/download/$STRIMZI_VERSION/strimzi-cluster-operator-$STRIMZI_VERSION.yaml | sed -E "s/namespace: (.*)/namespace: $NAMESPACE/" | kubectl delete -n $NAMESPACE -f -