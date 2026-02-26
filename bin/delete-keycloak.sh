#!/bin/sh

echo
echo "Delete Keycloak with Postgres"

echo
echo "* Delete 'keycloak'         (kubernetes/keycloak-realms-configmap.yaml | keycloak-postgres-ssl.yaml)"
kubectl -n $NAMESPACE delete -f kubernetes/keycloak-postgres-ssl.yaml
kubectl -n $NAMESPACE delete -f kubernetes/keycloak-realms-configmap.yaml

echo
echo "* Delete 'postgres'         (kubernetes/postgres.yaml)"
kubectl -n $NAMESPACE delete -f kubernetes/postgres.yaml

echo
echo "* Delete volume (pvc)      (kubernetes/postgres-pvc.yaml)"
kubectl -n $NAMESPACE delete -f kubernetes/postgres-pvc.yaml

echo
echo "* Delete the keycloak CA secret  (secret/oauth-server-cert)"
kubectl -n $NAMESPACE delete secret oauth-server-cert 

echo
echo "* Delete the keycloak TLS keystore  (secret/keycloak-server-keystore)"
kubectl -n $NAMESPACE delete secret keycloak-server-keystore

