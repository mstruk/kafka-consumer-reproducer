#!/bin/bash

(echo "NAME STATUS IP_ADDRESS PORTS" && \
docker inspect $(docker ps -q) --format \
'{{.Name}} {{.State.Status}} {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}} {{range $p, $conf := .NetworkSettings.Ports}}{{range $conf}}{{.HostIP}}:{{.HostPort}}->{{$p}} {{end}}{{end}}') | column -t