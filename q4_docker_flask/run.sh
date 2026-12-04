#!/usr/bin/env bash
# Q4: build the Flask image and run it on :5000
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== TEARDOWN (not for record) ====================
docker rm -f student-portal >/dev/null 2>&1 || true

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: app.py, requirements.txt, Dockerfile
#
docker build -t student-portal:v1 .
docker run -d --name student-portal -p 5000:5000 student-portal:v1
curl -s --retry 20 --retry-delay 1 --retry-all-errors http://localhost:5000 | head -n 10
