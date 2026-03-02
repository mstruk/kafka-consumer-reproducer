# High %CPU on idle Kafka Consumer - Reproducer

This reproducer demonstrates a situation of a persistent 100% CPU usage on an idle Kafka Consumer after re-authentication failures when using SASL_OAUTHBEARER authentication mechanism.

It uses Docker Compose to run Keycloak (OAuth server), a Kafka broker, and two consumer instances.

The condition can be easily replicated when the number of consumers in a group exceeds the number of partitions in the consumed topic, resulting in idle consumers.

The condition can also happen on non-idle (assigned) Kafka Consumer but can be reproduced less often. Also the condition on a non-idle consumer tends to self-correct.

This reproducer has been developed and tested on macOS using Podman Desktop.


## Prerequisites

- Docker (or Podman) and Docker Compose
- Java 11+
- Maven


## Prepare the environment

The environment variables in `bin/setup-env.sh` and `.env` are already specified such that the reproducer should work out-of-the-box.


## Prepare CPU monitoring

One way to catch the 100% CPU usage is to run `docker stats` to monitor container resource usage:

    docker stats

Look for the `kafka-consumer` container(s) consuming very high %CPU.

Alternatively, you can run `top` on the host or in a VM where the Docker daemon is running.

For example when using Docker Machine:

    docker machine ssh
    top

The processes of most interest in this case are the `java` processes of USER 200 (those are the 'kafka-consumer' processes).

You can translate the process PID into the container name by running:

    bin/get-container-for-pid.sh


## Deploy Keycloak (OAuth authorization server)

    bin/deploy-keycloak.sh

This starts PostgreSQL and Keycloak. Keycloak is available at:
- HTTP:  http://localhost:8080
- HTTPS: https://localhost:8443
- Admin credentials: `admin` / `admin`

Follow the Keycloak log output:

    bin/tail-container.sh keycloak


## Deploy a single-broker Kafka

    bin/deploy-kafka.sh

This downloads the Strimzi OAuth libraries (if not already present), starts the Kafka broker, and creates the required topics.

Follow the log output:

    bin/tail-container.sh kafka


## Deploy two instances of the Kafka Consumer

Build the sources and create the Docker image:

    bin/rebuild-consumer.sh

Deploy two consumer instances which will result in one being assigned partitions to consume from the group and the other being idle:

    bin/deploy-consumer.sh

List the running services:

    bin/list-containers.sh

To tail individual consumers:

    docker logs -f kafka-consumer-1
    docker logs -f kafka-consumer-2

On macOS you can use a scripts that opens Terminal tabs for all the consumers:

    bin/log-clients-setup.sh

You can tail the merged logs of both the consumer service instances:

    docker-compose logs -f consumer


## Reproduce the 100% CPU usage issue

In the log output of the consumer containers you should see the following message for the client assigned partitions to consume:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [my-source-events-0]

And the following message for the idle client:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [] 


In the Kafka consumer logs there is a log entry like the following:

    2026-02-25 18:17:56:070 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] INFO ExpiringCredentialRefreshingLogin - [Principal=:service-account-kafka-client]: Expiring credential re-login sleeping until: Wed Feb 25 18:19:07 GMT 2026

Note the time, it should be a few minutes into the future. 

Without further wait, and before that time is reached stop the Keycloak container:

    bin/delete-keycloak.sh


Since both consumers were started at the same time they will have a re-login time difference of a few seconds at most.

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

At that point the idle Kafka consumer (sometimes the non-idle one or both) gets caught in the 100% CPU loop.

If on a first try the 100% CPU state isn't reproduced, try again:

    bin/delete-consumers.sh
    bin/list-containers.sh

    # wait for consumers to be removed

    bin/deploy-consumers.sh
    
    # Observe 'docker stats' or:
    #   bin/list-containers.sh

    bin/delete-keycloak.sh

    docker logs -f <CONSUMER_CONTAINER>

    # wait for re-login failures on both client instances
    
    bin/deploy-keycloak.sh

    # wait to see high CPU in `docker stats` for the consumer container


## Identify the idle client consumer instance

Run the command:

    bin/get-idle-consumer.sh

Or, manually identify it by the following steps.

List the running services:

    bin/list-container-ips.sh

Get consumer group information, note the HOST of the assigned consumer:

    bin/get-group-info.sh

The other consumer instance is idle.

Follow the log of the idle consumer by running:

    docker logs -f <container_name>


## Remote debugging the looping consumer

The consumer containers have remote debugging enabled on port 5005.

To connect a debugger to a specific consumer container run the following:

    bin/open-debug-port.sh CONTAINER_NAME LOCAL_PORT

For example:

    bin/open-debug-port.sh kafka-consumer-1 5006

This will create a 'debug' container called `kafka-consumer-1-debug` with port 5006 exposed on host's localhost, and a tunnel established to the target container's (`kafka-consumer-1`) port 5005.

You can then connect with the debugger to `localhost:5006`.


## Initial findings

