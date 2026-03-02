#!/bin/bash

docker exec kafka-broker sh -c "KAFKA_LOG4J_OPTS= KAFKA_OPTS=-XX:UseSVE=0 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka:9092 --describe --group event-processor-group" | grep -v "^$"