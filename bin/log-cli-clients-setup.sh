#! /bin/bash
#
# This script only works on macOS
#

source functions.sh

# Get the cli-client pods and opens logs to each and all of them
export -f open_tab
kubectl -n $NAMESPACE get pods | grep cli-consumer | awk '{print $1}' | xargs -I {} bash -c "open_tab \"kubectl -n $NAMESPACE logs -f {}\""
