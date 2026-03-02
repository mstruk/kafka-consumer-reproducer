#!/bin/bash

echo
echo "Deploy Kafka Consumer instances"

echo
echo "* Starting consumer services (2 replicas)..."
docker-compose up -d --scale consumer=2 consumer

echo
echo "* Waiting for consumers to start..."
sleep 3
docker-compose ps consumer

echo
echo "Consumer instances deployed"
echo
echo "To view combined logs:"
echo "  docker-compose logs -f consumer"
echo
echo "To view individual logs:"
echo "  docker logs -f kafka-consumer-1"
echo "  docker logs -f kafka-consumer-2"
echo
echo "To scale consumers:"
echo "  docker-compose up -d --scale consumer=N"