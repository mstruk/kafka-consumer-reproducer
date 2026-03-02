#!/bin/bash

echo
echo "Deploy Kafka broker with OAuth authentication"

echo
echo "* Downloading Strimzi OAuth libraries (if not already present)..."
if [ ! -d "compose/target/dependency" ] || [ -z "$(ls -A compose/target/dependency)" ]; then
  ./compose/download-strimzi-oauth.sh
else
  echo "  Strimzi OAuth libraries already present"
fi

echo
echo "* Starting Kafka broker and topic initialization..."
docker-compose up -d kafka kafka-init

echo
echo "* Waiting for Kafka to be ready..."
sleep 5
docker-compose ps

echo
echo "Kafka is available at 127.0.0.1 using hostname kafka:"
echo "  PLAINTEXT: kafka:9092"
echo "  OAUTH:     kafka:9094"
echo
echo If needing Kafka client access from the host, add 'kafka' to '/etc/hosts' using 'bin/add-hosts.sh' 
echo
echo "To view logs:"
echo "  docker logs -f kafka-broker"
