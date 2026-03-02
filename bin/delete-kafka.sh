#!/bin/bash

echo
echo "Stop Kafka broker"

echo
echo "* Stopping kafka and kafka-init services..."
docker-compose stop kafka kafka-init

echo
echo "Kafka stopped"
echo
echo "To remove the containers (and their data volumes) completely:"
echo "  docker-compose rm -f kafka kafka-init"
echo "  docker volume rm kafka-reproducer_kafka-data"
