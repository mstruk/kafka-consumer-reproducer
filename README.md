# High %CPU on Kafka Consumer - Reproducer

This reproducer demonstrates a situation of a persistent 100% CPU usage on a Kafka Consumer (especially idle one) after re-authentication failures when using SASL_OAUTHBEARER authentication mechanism.

It uses Docker Compose to run Keycloak (OAuth server), a Kafka broker, and two consumer instances.

The condition can be easily replicated when the number of consumers in a group exceeds the number of partitions in the consumed topic, resulting in idle consumers.

The condition can also happen on non-idle (assigned) Kafka consumer but can be reproduced less often. Also the condition on a non-idle consumer tends to self-correct.

This reproducer has been developed and tested on macOS using Podman Desktop.


## Prerequisites

- Docker (or Podman) and Docker Compose
- Java 11+
- Maven


## Prepare the environment

The environment variables in `bin/setup-env.sh` and `.env` are already specified such that the reproducer should work out-of-the-box.

The commands use `docker` and `docker-compose`.
If you use Podman or Podman Desktop, you should can use `podman` instead of `docker` or create a symbolic link called `docker` within your PATH that points to your `podman` executable.


## Prepare CPU monitoring

One way to catch the 100% CPU usage is to run `docker stats` to monitor container resource usage:

    docker stats

Look for the `kafka-consumer` container(s) consuming very high %CPU.

Alternatively, you can run `top` on the host or in a VM where the Docker daemon is running.

For example when using Docker Desktop or Podman Desktop:

    docker machine ssh
    top

The processes of most interest in this case are the `java` processes of USER 200 (those are the 'kafka-consumer' processes).

You can translate the process PID into the container name by running:

    bin/get-container-for-pid.sh


## Deploy Keycloak (OAuth authorization server)

    bin/deploy-keycloak.sh


## Deploy a single-broker Kafka

    bin/deploy-kafka.sh

This downloads the Strimzi OAuth libraries (if not already present), starts the Kafka broker, and creates the required topics.

Follow the log output:

    bin/tail-container.sh kafka-broker


## Deploy two instances of the Kafka Consumer

Build the sources and create the Docker image:

    bin/rebuild-consumer.sh

Deploy two consumer instances which will result in one being assigned partitions to consume from the group and the other being idle:

    bin/deploy-consumers.sh

List the running services:

    bin/list-containers.sh

To tail individual consumers:

    docker logs -f kafka-consumer-1
    docker logs -f kafka-consumer-2

You can tail the merged logs of both the consumer service instances:

    docker-compose logs -f consumer


## Reproduce the 100% CPU usage issue

In the log output of the consumer containers you should see the following message for the client assigned partitions to consume:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [my-source-events-0]

And the following message for the idle client:

    2026-02-25 18:18:02:280 +0000 [main] INFO ConsumerRebalanceListenerInvoker - [Consumer clientId=consumer-event-processor-group-1, groupId=event-processor-group] Adding newly assigned partitions: [] 


In the Kafka consumer logs there is a log entry like the following:

    2026-02-25 18:17:56:070 +0000 [kafka-expiring-relogin-thread-service-account-kafka-client] INFO ExpiringCredentialRefreshingLogin - [Principal=:service-account-kafka-client]: Expiring credential re-login sleeping until: Wed Feb 25 18:19:07 GMT 2026

Note the time, it should be up to a minute or two in the future. 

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

    bin/deploy-consumers.sh
    
    bin/delete-keycloak.sh

    # observe consumer logs
    docker logs -f kafka-consumer-1
    docker logs -f kafka-consumer-2

    # wait for re-login failures on both consumer instances
    
    bin/deploy-keycloak.sh

    # wait to see high CPU in `top` / `docker stats` for the consumer container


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

After a good amount of remote debugging my findings are as follows.

The underlying cause of the issue seems to be an inconsistent internal state of the Heartbeat Timer which becomes permanently expired, causing zero sleep time for the polling thread which as a result consumes all the CPU alloted to the thread (busy-wait loop).

The situation occurs if client re-authentication fails (as a result of a temporary OAuth authorization server failure), and when after repeated attempts it succeeds as the authorization server becomes available again.

There is a workaround for the issue, but the client application has to be very carefully implemented to work around it.

In this reproducer if lines 129-134 in [GenericExampleConsumer.java](src/main/java/io/strimzi/examples/consumer/GenericExampleConsumer.java#L129-L134) are uncommented, and the consumer is rebuilt and redeployed, the issue will go away due to the creation of a new KafkaConsumer instance (with consistent state of the Heartbeat Timer) every time the authentication or authorization issue occurs.

Some messaging frameworks like SmallRye and Quarkus that abstract away the KafkaConsumer use, make it possible for client applications to handle the exceptions, but the developers needs to specifically know how to do that. Also, to implementa re-initialization of the KafkaConsumer through such frameworks is more complicated and easy to get wrong and requires getting access to otherwise abstracted away Kafka Clients details.

The best way to address this issue would be for Heartbeat Timer to not get into an inconsistent state in the first place, or detect and recover the inconsistency if getting into one.

An example stacktrace:

``` bash
"main" #1 [3] prio=5 os_prio=0 cpu=174838.97ms elapsed=378.30s tid=0x0000ffffaea028d0 nid=3 runnable  [0x0000ffffad52e000]
   java.lang.Thread.State: RUNNABLE
	at sun.nio.ch.EPoll.wait(java.base@21.0.10/Native Method)
	at sun.nio.ch.EPollSelectorImpl.doSelect(java.base@21.0.10/Unknown Source)
	at sun.nio.ch.SelectorImpl.lockAndDoSelect(java.base@21.0.10/Unknown Source)
	- locked <0x00000007187a42e0> (a sun.nio.ch.Util$2)
	- locked <0x00000007187a41c8> (a sun.nio.ch.EPollSelectorImpl)
	at sun.nio.ch.SelectorImpl.selectNow(java.base@21.0.10/Unknown Source)        <--- Due to timeout==0 selectNow() is called - no sleep

	at org.apache.kafka.common.network.Selector.select(Selector.java:878)
	at org.apache.kafka.common.network.Selector.poll(Selector.java:470)
	at org.apache.kafka.clients.NetworkClient.poll(NetworkClient.java:645)        <--- timeout==0
    (https://github.com/apache/kafka/blob/4.2.0/clients/src/main/java/org/apache/kafka/clients/NetworkClient.java#L645)

	at org.apache.kafka.clients.consumer.internals.ConsumerNetworkClient.poll(ConsumerNetworkClient.java:282)  <--- calculated pollTimeout is always 0, timer.remainingMs() == 0
    (https://github.com/apache/kafka/blob/4.2.0/clients/src/main/java/org/apache/kafka/clients/consumer/internals/ConsumerNetworkClient.java#L282)


	at org.apache.kafka.clients.consumer.internals.ConsumerNetworkClient.poll(ConsumerNetworkClient.java:253)
	at org.apache.kafka.clients.consumer.internals.ClassicKafkaConsumer.pollForFetches(ClassicKafkaConsumer.java:714)
	at org.apache.kafka.clients.consumer.internals.ClassicKafkaConsumer.poll(ClassicKafkaConsumer.java:645)    <--- This is the poll() loop, running and looping for 1 second before returning 
    (https://github.com/apache/kafka/blob/4.2.0/clients/src/main/java/org/apache/kafka/clients/consumer/internals/ClassicKafkaConsumer.java#L645)

	at org.apache.kafka.clients.consumer.internals.ClassicKafkaConsumer.poll(ClassicKafkaConsumer.java:624)
	at org.apache.kafka.clients.consumer.KafkaConsumer.poll(KafkaConsumer.java:899)    <--- At this point poll(Duration) is invoked with 1 second duration 
    (https://github.com/apache/kafka/blob/4.2.0/clients/src/main/java/org/apache/kafka/clients/consumer/KafkaConsumer.java#L899)

	at io.strimzi.examples.consumer.GenericExampleConsumer.main(GenericExampleConsumer.java:115)
```

In the 100% CPU client the timeout variable in ConsumerNetworkClient.poll()#L282 and NetworkClient.poll()#L645 is always 0.

That results in relentless sun.nio.ch.SelectorImpl.selectNow() calls with no timeout, that return immediately rather than wait a few milliseconds. As a result the CPU is never released, and cycles in a tight loop.

