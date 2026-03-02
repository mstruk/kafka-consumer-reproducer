#!/bin/bash

echo
echo "Stop Keycloak and Postgres"

echo
echo "* Stopping keycloak and postgres services..."
docker-compose stop keycloak postgres

echo
echo "Keycloak and Postgres stopped"
echo
echo "To remove the containers (and their data volumes) completely:"
echo "  docker-compose rm -f keycloak postgres"
echo "  docker volume rm kafka-reproducer_postgres-data"

