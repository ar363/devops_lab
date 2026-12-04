#!/usr/bin/env bash
# Q1: init a repo, commit, push (to a local bare repo), serve the form on :8001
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

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: index.html
#
mkdir student-portal && cd student-portal
cp ../index.html .                      # record: cat > index.html (write the file)
git init
git config user.name "Your Name"
git config user.email "you@example.com"
git add index.html
git commit -m "Initial commit: add registration form"
git remote add origin git@github.com:YOUR_USERNAME/student-portal.git
git branch -M main
git push -u origin main
git log --oneline
git remote -v

# ==================== SERVE (not for record) ====================
nohup python3 -m http.server 8001 --bind 127.0.0.1 -d "$PWD" > "$HERE/server.log" 2>&1 &
echo $! > "$HERE/server.pid"
echo "Form: http://localhost:8001"
