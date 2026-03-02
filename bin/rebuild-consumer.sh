#!/bin/bash

echo
echo "Rebuild consumer application"

echo
echo "* Building with Maven..."
mvn clean install

echo
echo "* Building Docker image..."
docker-compose build --no-cache consumer

echo
echo "Consumer image rebuilt successfully"
echo
echo "To deploy the updated consumer:"
echo "  bin/deploy-consumers.sh"
echo
echo "or:"
echo "  docker-compose up -d --scale consumer=2 consumer"

