#!/bin/bash

mvn clean install
docker build -t $DOCKER_REPO/cli-consumer -f src/main/docker/Dockerfile --no-cache .

docker push $DOCKER_REPO/cli-consumer

