#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"${ROOT_DIR}/scripts/render-manifests.sh"
kubectl apply -f "${ROOT_DIR}/k8s/rendered"
kubectl -n "${K8S_NAMESPACE:-devops-demo}" rollout status deploy/backend
kubectl -n "${K8S_NAMESPACE:-devops-demo}" rollout status deploy/frontend

