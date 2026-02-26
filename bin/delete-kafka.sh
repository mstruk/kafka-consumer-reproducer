#!/bin/bash

kubectl -n $NAMESPACE delete -f kubernetes/kafka-topics.yaml
kubectl -n $NAMESPACE delete -f kubernetes/kafka-instance-oauth.yaml
kubectl -n $NAMESPACE delete secret oauth-kafka-client-secret
