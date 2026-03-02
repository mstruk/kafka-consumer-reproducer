#!/bin/bash
# Downloads Strimzi OAuth libraries and their transitive dependencies for Kafka broker
# Uses the maven-dependency-plugin configured in compose/pom.xml

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Downloading Strimzi OAuth libraries and transitive dependencies via Maven..."

mvn -f "$SCRIPT_DIR/pom.xml" dependency:copy-dependencies

echo "Strimzi OAuth libraries and transitive dependencies downloaded successfully"

# Made with Bob
