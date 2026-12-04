#!/usr/bin/env bash
# Q5: ps / images / stop / rm / rmi on a throwaway copy, so Q4 keeps running
set -euo pipefail
docker image inspect student-portal:v1 >/dev/null 2>&1 || "$(dirname "$(readlink -f "$0")")/../q4_docker_flask/run.sh"
docker rm -f portal-demo >/dev/null 2>&1 || true
set -x
docker tag student-portal:v1 student-portal:demo
docker run -d --name portal-demo student-portal:demo
docker ps
docker ps -a
docker images
docker stop portal-demo
docker rm portal-demo
docker rmi student-portal:demo
docker ps
