#!/bin/sh

echo
echo "Setup Keycloak with SSL and with Postgres"

echo
echo "* Create volume (pvc)      (kubernetes/postgres-pvc.yaml)"
kubectl -n $NAMESPACE create -f kubernetes/postgres-pvc.yaml

echo
echo "* Start 'postgres'         (kubernetes/postgres.yaml)"
kubectl -n $NAMESPACE create -f kubernetes/postgres.yaml
kubectl -n $NAMESPACE wait pod/postgres --for=condition=Ready --timeout=300s

echo
echo "* Install the Keycloak server private key as a secret  (secret/keycloak-server-keystore)"
kubectl -n $NAMESPACE create secret generic keycloak-server-keystore --from-file=kubernetes/keycloak.server.keystore.p12

echo
echo "* Install the Keycloak CA as a secret  (secret/oauth-server-cert)"
kubectl -n $NAMESPACE create secret generic oauth-server-cert --from-file=kubernetes/keycloak-ca.crt

echo
echo "* Start 'keycloak'         (kubernetes/keycloak-realms-configmap.yaml | keycloak-postgres-ssl.yaml)"
kubectl -n $NAMESPACE create -f kubernetes/keycloak-realms-configmap.yaml
kubectl -n $NAMESPACE apply -f kubernetes/keycloak-postgres-ssl.yaml
kubectl -n $NAMESPACE wait pod/keycloak --for=condition=Ready --timeout=300s

echo
echo "* Expose Keycloak port    (http://keycloak:8080)"

PID=$(ps aux | grep port-forward | grep 8080:8080 | awk '{print $2}')
if [ "$PID" != "" ]; then
  kill $PID
fi

kubectl -n $NAMESPACE port-forward svc/keycloak 8080:8080 2>&1 > /tmp/kube_port_forward_8080.log &

PID=$(ps aux | grep port-forward | grep 8080:8080 | awk '{print $2}')
echo "Remove the port-forward using:"
echo "  kill $PID"
echo "See the log using:"
echo "  cat /tmp/kube_port_forward_8080.log"

echo
echo "* Expose Keycloak port    (https://keycloak:8443)"
PID=$(ps aux | grep port-forward | grep 8443:8443 | awk '{print $2}')
if [ "$PID" != "" ]; then
  kill $PID
fi

kubectl -n $NAMESPACE port-forward svc/keycloak 8443:8443 2>&1 > /tmp/kube_port_forward_8443.log &

PID=$(ps aux | grep port-forward | grep 8443:8443 | awk '{print $2}')
echo "Remove the port-forward using:"
echo "  kill $PID"
echo "See the log using:"
echo "  cat /tmp/kube_port_forward_8443.log"

