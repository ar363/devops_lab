#!/usr/bin/env bash
# Q7: NodePort service on :30080, scale to 3 replicas
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
export PATH="$PWD/../.bin:$PATH"
k() { kubectl --context kind-lab "$@"; }
k get deployment student-portal-deploy >/dev/null 2>&1 || ../q6_k8s_deploy/run.sh
k apply -f service-nodeport.yaml
k scale deployment student-portal-deploy --replicas=3
k rollout status deployment/student-portal-deploy --timeout=180s
k get pods -l app=student-portal
k get svc student-portal-nodeport
k get nodes -o wide
curl -sf --retry 20 --retry-delay 2 --retry-all-errors http://localhost:30080
echo; echo "App: http://localhost:30080"
