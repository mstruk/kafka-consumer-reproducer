#! /bin/bash
#
# This script only works on macOS
#

source bin/functions.sh

# Get the consumer containers and open logs to each in a new Terminal tab
export -f open_tab
docker-compose ps --format "{{.Name}}" consumer | xargs -I {} bash -c "open_tab \"docker logs -f {}\""
