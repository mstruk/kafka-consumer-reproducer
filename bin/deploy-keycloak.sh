#!/bin/bash

echo
echo "Setup Keycloak with SSL and with Postgres"

echo
echo "* Starting postgres and keycloak services..."
docker-compose up -d postgres keycloak

echo
echo "* Waiting for services to be healthy..."
docker-compose ps

echo
echo "Keycloak is available at:"
echo "  HTTP:  http://localhost:8080"
echo "  HTTPS: https://localhost:8443"
echo "  Admin credentials: admin/admin"
echo
echo "To view logs:"
echo "  docker logs -f kafka-keycloak"
echo "  docker logs -f kafka-postgres"

