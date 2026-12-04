#!/usr/bin/env bash
# Q4: build the Flask image and run it on :5000
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
docker build -t student-portal:v1 .
docker rm -f student-portal >/dev/null 2>&1 || true
docker run -d --name student-portal --restart unless-stopped -p 127.0.0.1:5000:5000 student-portal:v1
curl -sf --retry 20 --retry-delay 1 --retry-all-errors http://localhost:5000
echo; echo "App: http://localhost:5000"
