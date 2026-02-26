#!/bin/bash

kubectl -n $NAMESPACE create secret generic oauth-kafka-client-secret --from-literal=clientSecret=kafka-secret
kubectl -n $NAMESPACE create -f kubernetes/kafka-instance-oauth.yaml
kubectl -n $NAMESPACE create -f kubernetes/kafka-topics.yaml
