#!/usr/bin/env bash
# Q6: create a kind cluster, load the Q4 image, apply the Deployment
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
export PATH="$PWD/../.bin:$PATH"
docker image inspect student-portal:v1 >/dev/null 2>&1 || ../q4_docker_flask/run.sh
kind get clusters | grep -qx lab || kind create cluster --name lab --config kind.yaml --wait 180s
kind export kubeconfig --name lab
kind load docker-image student-portal:v1 --name lab
kubectl --context kind-lab apply -f deployment.yaml
kubectl --context kind-lab rollout status deployment/student-portal-deploy --timeout=180s
kubectl --context kind-lab get deployments
kubectl --context kind-lab get pods -l app=student-portal
kubectl --context kind-lab logs deployment/student-portal-deploy
