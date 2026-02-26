# High %CPU on idle Kafka Consumer - Reproducer

This reproducer was tested on macOS with Podman Desktop running Kind, set up to use a docker registry running as a docker container.


## Prepare the environment

Make sure the necessary environment variables are set, customize these for your local environment:

    source bin/setup-env.sh

If you want to start the Kafka client locally and have it connect to the Kafka broker running in Kubernetes, you need to add to your `/etc/hosts` the following entries:

    127.0.0.1    keycloak
    127.0.0.1    kafka-kafka-bootstrap
    127.0.0.1    kafka-broker-0.kafka-kafka-brokers.${NAMESPACE}.svc

Where you have to replace ${NAMESPACE} with the actual value configured in `bin/setup-env.sh`
You can use `./bin/add-hosts.sh` to add these entries to your `/etc/hosts` file.

You do not need this if you deploy the client to Kubernetes using `bin/deploy-cli-consumer.sh`.


## Prepare CPU monitoring

This reproducer deploys the kafka client to Kubernetes. One way to catch the 100% CPU usage is to open a shell into the system where Kubernetes is deployed and run `top`.

For example, if running Kind you can issue the following command:

    docker exec -it kind-control-plane top

Look for the java process with USER ID `200` that's consuming very high %CPU.

Its PID can be used to identify the pod in Kind:

    bin/get-pod-by-pid.sh $PID


## Deploy Keycloak (OAuth authorization server) to Kubernetes

    bin/deploy-keycloak.sh


## Deploy Strimzi CRDs and Operators to Kubernetes

    bin/deploy-strimzi.sh


## Deploy a single-broker Kafka via Strimzi Kafka CR

    bin/deploy-kafka.sh

Follow the log output:

    bin/tail-kafka.sh


## Deploy two pods of the Kafka Consumer

Build the sources, create docker images and push the images to the registry:

    bin/rebuild-cli-consumer.sh

Deploy two consumer pods which will result in one pod being assigned partitions to consume from the group and the other being idle:

    bin/deploy-cli-consumer.sh

List the pods:

    bin/list-pods.sh

Tail each of the `cli-consumer` pods by using the pod names:

    bin/tail-pod.sh $POD_NAME


## Identify the idle client consumer instance

Run the command:

    bin/get-idle-consumer.sh

Or, manually identify it by the following steps.

List the pods, note the IP addresses for `cli-consumer-` pods:

    bin/list-pods.sh

Get consumer group information, note the IP address of the assigned consumer:

    bin/get-group-info.sh

The other consumer is idle.

Follow the log of the idle consumer by running:

    bin/tail-pod.sh POD_NAME


## Reproduce the 100% CPU usage issue

In the log output of the `cli-consumer` pods you should see the following message for the client assigned partitions to consume:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [my-source-events-0]

And the following message for the idle client:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [] 


In the Kafka consumer logs there is a log entry like the following:

    2026-02-25 18:17:56:070 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] INFO ExpiringCredentialRefreshingLogin - [Principal=:service-account-kafka-client]: Expiring credential re-login sleeping until: Wed Feb 25 18:19:07 GMT 2026

Note the time, it should be a few minutes into the future. 

At this point delete the Keycloak pod:

    bin/delete-keycloak.sh


Observe the Kafka consumer logs as the time is reached to re-login.
Due to authorization server now not being available the attempt for re-login will fail and the logic will keep retrying.

You should see it fail for both Kafka consumer instances.

At this point bring the Keycloak back up again:

    bin/deploy-keycloak.sh

 
 Observe the re-login operation succeed as the client makes a successful request to Keycloak token endpoint to obtain a new access token. 

    2026-02-25 18:19:47:589 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] INFO ExpiringCredentialRefreshingLogin - [Principal=service-account-kafka-client]: Expiring credential valid from Wed Feb 25 18:19:47 GMT 2026 to Wed Feb 25 18:21:17 GMT 2026
    2026-02-25 18:19:47:590 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] WARN ExpiringCredentialRefreshingLogin - [Principal=:service-account-kafka-client]: Expiring credential expires at Wed Feb 25 18:21:17 GMT 2026, so buffer times of 60 and 300 seconds at the front and back, respectively, cannot be accommodated.  We will refresh at Wed Feb 25 18:20:59 GMT 2026.
    2026-02-25 18:19:47:590 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] INFO ExpiringCredentialRefreshingLogin - [Principal=:service-account-kafka-client]: Expiring credential re-login sleeping until: Wed Feb 25 18:20:59 GMT 2026


That is followed after a few seconds by one or more re-authentication attempts which may keep failing for some time due to Keycloak still not being reachable from Kafka broker.

It can take up to several minutes for things to stabilize and both clients achieve successful re-authentication.

But at that point the idle Kafka consumer gets caught in the 100% CPU loop.

If on a first try the 100% CPU state isn't reproduced, try again:

    bin/delete-cli-consumer.sh
    bin/list-pods.sh

    # wait for Terminating pods to be deleted

    bin/deploy-cli-consumer.sh
    bin/list-pods.sh

    bin/delete-keycloak.sh

    bin/tail-pod.sh $CONSUMER_POD

    # wait for re-login failures on both client instances
    
    bin/deploy-keycloak.sh

    # wait to see high CPU in `top` for `java` process from user 200


## Remote debugging the looping consumer

You can get the pod name from the PID of the 100% CPU process:

    POD_NAME=$(bin/get-pod-for-pid.sh $PID)

You can then open the tunnel to the 5005 port of the pod:

    bin/open-debug-port.sh $POD_NAME 5005 5005

You can then connect with the debugger to `localhost:5005`.

If you want a different local port, e.g. 5006, you can use:

    bin/open-debug-port.sh $POD_NAME 5006 5005
