#!/usr/bin/env bash
# Q5: ps / images / stop / rm / rmi on a throwaway copy, so Q4 keeps running
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== SETUP (not for record) ====================
docker build -t student-portal:v1 .
docker rm -f student-portal >/dev/null 2>&1 || true
docker run -d --name student-portal -p 5000:5000 student-portal:v1

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: none, commands only
# NOT for record: app.py, requirements.txt, Dockerfile (copies from q4)
#
docker ps
docker ps -a
docker images
docker stop student-portal
docker rm student-portal
docker rmi student-portal:v1

# ==================== RESTORE (not for record) ====================
docker build -t student-portal:v1 .
docker rm -f student-portal >/dev/null 2>&1 || true
docker run -d --name student-portal -p 5000:5000 student-portal:v1    # leave the app running
