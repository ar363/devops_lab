#!/usr/bin/env bash
# Q2: branch update-form, add Department, merge into main, push; serve on :8002
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== TEARDOWN (not for record) ====================
[ -f server.pid ] && kill "$(cat server.pid)" 2>/dev/null || true
rm -rf student-portal remote.git work

# ==================== SETUP (not for record) ====================
HERE="$PWD"
git init -q --bare -b main remote.git
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.$HERE/remote.git.insteadOf"
export GIT_CONFIG_VALUE_0="git@github.com:YOUR_USERNAME/student-portal.git"
git init -q -b main student-portal
cp initial.html student-portal/index.html
cd student-portal
git config user.name "Your Name"
git config user.email "you@example.com"
git add index.html
git commit -qm "Initial commit: add registration form"
git remote add origin git@github.com:YOUR_USERNAME/student-portal.git
git push -qu origin main

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: only the line added to index.html:
#   <label>Department: <input type="text" name="department" required></label><br>
# NOT for record: initial.html
#
git checkout -b update-form
cp ../index.html index.html             # record: edit index.html, add Department line
git add index.html
git commit -m "Add Department field to registration form"
git checkout main
git merge update-form
git push origin main
git branch -d update-form
git push origin --delete update-form || true   # errors here: branch was never pushed
git branch
git show HEAD:index.html | sed -n '1,120p'

# ==================== SERVE (not for record) ====================
nohup python3 -m http.server 8002 --bind 127.0.0.1 -d "$PWD" > "$HERE/server.log" 2>&1 &
echo $! > "$HERE/server.pid"
echo "Form: http://localhost:8002"
