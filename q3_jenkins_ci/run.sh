#!/usr/bin/env bash
# Q3: Jenkins freestyle job on :8080; a git push triggers a build via a post-receive hook
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
J=http://localhost:8080
docker rm -f lab-jenkins >/dev/null 2>&1 || true
rm -rf repo work
git init -q --bare -b main repo/site.git
git init -q -b main work
cp index.html work/
git -C work config user.name  >/dev/null || git -C work config user.name "Student"
git -C work config user.email >/dev/null || git -C work config user.email "student@example.com"
git -C work add index.html
git -C work commit -qm "Initial page"
git -C work remote add origin ../repo/site.git
git -C work push -qu origin main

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
push() { git -C work commit -qam "$1"; git -C work push origin main; }

# first push gives the job its first build, the second shows an HTML change triggering one
git -C work commit -q --allow-empty -m "Trigger first build"
git -C work push origin main
wait_build 1
sed -i 's#<h1>Student Portal</h1>#<h1>Student Portal - Updated</h1>#' work/index.html
push "Tiny update: change heading for CI test"
wait_build 2
curl -s $J/job/student-portal-site/2/consoleText
echo "Jenkins: $J/job/student-portal-site/"
