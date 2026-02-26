#!/bin/bash

kubectl -n $NAMESPACE exec -ti kafka-broker-0 -- ./bin/kafka-consumer-groups.sh --bootstrap-server kafka-broker-0:9092 --describe --group event-processor-group