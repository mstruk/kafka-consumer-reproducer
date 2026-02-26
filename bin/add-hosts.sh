#!/bin/bash

echo "127.0.0.1       keycloak \n\
127.0.0.1       kafka-kafka-bootstrap \n\
127.0.0.1       kafka-broker-0.kafka-kafka-brokers.$NAMESPACE.svc.cluster.local" | envsubst | sudo tee -a /etc/hosts > /dev/null
