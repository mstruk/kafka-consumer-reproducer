#!/bin/bash

echo "127.0.0.1       keycloak \n\
127.0.0.1       kafka" | sudo tee -a /etc/hosts > /dev/null
