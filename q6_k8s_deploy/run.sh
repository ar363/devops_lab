#!/usr/bin/env bash
# Q6: create a kind cluster, load the Q4 image, apply the Deployment
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== SETUP (not for record) ====================
export PATH="$PWD/../.bin:$PATH"
docker build -t student-portal:v1 .
kind get clusters | grep -qx lab || kind create cluster --name lab --config kind.yaml --wait 180s
kind export kubeconfig --name lab
kind load docker-image student-portal:v1 --name lab
kubectl config use-context kind-lab

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: deployment.yaml
#   (manual's image line: YOUR_DOCKER_REGISTRY/student-portal:v1, no imagePullPolicy)
# NOT for record: kind.yaml, app.py, requirements.txt, Dockerfile
#
kubectl apply -f deployment.yaml
kubectl rollout status deployment/student-portal-deploy --timeout=180s
kubectl get deployments
kubectl get pods -l app=student-portal
kubectl logs deployment/student-portal-deploy    # record: kubectl logs <pod-name>
