#!/usr/bin/env bash
# Q7: NodePort service on :30080, scale to 3 replicas
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== SETUP (not for record) ====================
export PATH="$PWD/../.bin:$PATH"
docker build -t student-portal:v1 .
kind get clusters | grep -qx lab || kind create cluster --name lab --config kind.yaml --wait 180s
kind export kubeconfig --name lab
kind load docker-image student-portal:v1 --name lab
kubectl --context kind-lab apply -f deployment.yaml
kubectl --context kind-lab rollout status deployment/student-portal-deploy --timeout=180s
kubectl config use-context kind-lab

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: service-nodeport.yaml
# NOT for record: deployment.yaml (q6), kind.yaml, app.py, requirements.txt, Dockerfile
#
kubectl apply -f service-nodeport.yaml
kubectl get svc student-portal-nodeport
kubectl get nodes -o wide
curl -s --retry 20 --retry-delay 2 --retry-all-errors http://localhost:30080 | head -n 10   # record: http://<node-ip>:30080
kubectl scale deployment student-portal-deploy --replicas=3
kubectl rollout status deployment/student-portal-deploy --timeout=180s
kubectl get pods -l app=student-portal
