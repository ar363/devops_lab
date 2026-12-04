#!/usr/bin/env bash
# Q3: Jenkins freestyle job on :8080; a git push triggers a build via a post-receive hook
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== TEARDOWN (not for record) ====================
docker rm -f lab-jenkins >/dev/null 2>&1 || true
rm -rf repo work student-portal

# ==================== SETUP (not for record) ====================
HERE="$PWD"
J=http://localhost:8080
git init -q --bare -b main repo/site.git
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.$HERE/repo/site.git.insteadOf"
export GIT_CONFIG_VALUE_0="git@github.com:YOUR_USERNAME/student-portal.git"
git clone -q repo/site.git student-portal 2>/dev/null
cp index.html student-portal/
cd student-portal
git config user.name "Your Name"
git config user.email "you@example.com"
git add index.html
git commit -qm "Initial commit: add registration form"
git push -qu origin main
cd "$HERE"
docker build -t lab-jenkins .
docker run -d --name lab-jenkins --restart unless-stopped -p 127.0.0.1:8080:8080 \
  -v "$PWD/repo:/repo:ro,z" lab-jenkins

echo "Waiting for Jenkins..."
timeout 300 bash -c "until curl -sf $J/job/student-portal-site/api/json >/dev/null; do sleep 3; done"

# local stand-in for the GitHub webhook
cat > repo/site.git/hooks/post-receive <<HOOK
#!/bin/sh
curl -s "$J/git/notifyCommit?url=file:///repo/site.git"
HOOK
chmod +x repo/site.git/hooks/post-receive
wait_build() { timeout 180 bash -c "until curl -sf $J/job/student-portal-site/$1/api/json | grep -q '\"result\":\"SUCCESS\"'; do sleep 3; done"; }
git -C student-portal commit -q --allow-empty -m "Trigger first build"
git -C student-portal push -q origin main
wait_build 1
cd student-portal

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: none (job.xml and Dockerfile are NOT for record)
# WRITE these Jenkins UI steps instead:
#   1. New Item > student-portal-site > Freestyle project
#   2. Source Code Management > Git > repository URL
#   3. Build Triggers > GitHub hook trigger for GITScm polling
#   4. Build step > Execute shell:
#        echo "Building student-portal"
#        ls -la
#        echo "Contents of index.html:"
#        sed -n '1,80p' index.html
#   5. GitHub > Settings > Webhooks > http://<jenkins>/github-webhook/ (push event)
#
git checkout -b tiny-update
sed -i "s/Event Registration/Event Registration - Updated/" index.html
git add index.html
git commit -m "Tiny update: change heading for CI test"
git push -u origin tiny-update
git checkout main
git merge tiny-update
git push origin main

# ==================== CHECK (not for record) ====================
wait_build 2
curl -s $J/job/student-portal-site/2/consoleText
echo "Jenkins: $J/job/student-portal-site/"
