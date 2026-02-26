#!/bin/bash

if [[ "$STRIMZI_VERSION" == "" ]]; then
  STRIMZI_VERSION=0.48.0
fi

echo "Deploying Strimzi version $STRIMZI_VERSION"

curl -L https://github.com/strimzi/strimzi-kafka-operator/releases/download/$STRIMZI_VERSION/strimzi-cluster-operator-$STRIMZI_VERSION.yaml 2>/dev/null | sed -E "s/namespace: (.*)/namespace: $NAMESPACE/" | kubectl apply -n $NAMESPACE -f -

