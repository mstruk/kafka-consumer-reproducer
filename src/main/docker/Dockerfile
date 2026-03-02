FROM apache/kafka:4.2.0

WORKDIR /deployments

COPY --chown=200 target/lib/ /deployments/
COPY --chown=200 target/*.jar /deployments/
COPY --chown=200 src/main/docker/*.sh /deployments/
COPY --chown=200 src/main/resources/* /deployments/

USER 200


