#!/bin/bash

echo
echo "Stop and remove consumer instances"

echo
echo "* Stopping consumer service..."
docker-compose stop consumer

echo
echo "* Removing consumer containers..."
docker-compose rm -f consumer

echo
echo "Consumer instances stopped and removed"