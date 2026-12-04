#!/usr/bin/env bash
# Q2: branch update-form, add Department, merge into main, push; serve on :8002
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[ -f server.pid ] && kill "$(cat server.pid)" 2>/dev/null || true
rm -rf work remote.git
git init -q --bare -b main remote.git
git init -q -b main work
cp ../q1_git_form/index.html work/
cd work
git config user.name  >/dev/null || git config user.name "Student"
git config user.email >/dev/null || git config user.email "student@example.com"
git add index.html
git commit -qm "Initial commit: add registration form"
git remote add origin ../remote.git
git push -qu origin main
set -x
git checkout -b update-form
cp ../index.html index.html
git commit -am "Add Department field to registration form"
git branch
git checkout main
git merge update-form
git push origin main
git branch -d update-form
git log --oneline
set +x
cd ..
nohup python3 -m http.server 8002 --bind 127.0.0.1 -d work > server.log 2>&1 &
echo $! > server.pid
echo "Form: http://localhost:8002"
