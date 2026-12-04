#!/usr/bin/env bash
# Q1: init a repo, commit, push (to a local bare repo), serve the form on :8001
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[ -f server.pid ] && kill "$(cat server.pid)" 2>/dev/null || true
rm -rf work remote.git
git init -q --bare -b main remote.git
git init -b main work
cp index.html work/
cd work
git config user.name  >/dev/null || git config user.name "Student"
git config user.email >/dev/null || git config user.email "student@example.com"
git add index.html
git commit -m "Initial commit: add registration form"
git remote add origin ../remote.git
git push -u origin main
git log --oneline
git remote -v
cd ..
nohup python3 -m http.server 8001 --bind 127.0.0.1 -d work > server.log 2>&1 &
echo $! > server.pid
echo "Form: http://localhost:8001"
