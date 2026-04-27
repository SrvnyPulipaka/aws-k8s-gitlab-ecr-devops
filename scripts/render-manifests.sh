#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RENDER_DIR="${ROOT_DIR}/k8s/rendered"

: "${APP_HOST:?APP_HOST is required}"
: "${FRONTEND_IMAGE:?FRONTEND_IMAGE is required}"
: "${BACKEND_IMAGE:?BACKEND_IMAGE is required}"

export K8S_NAMESPACE="${K8S_NAMESPACE:-devops-demo}"
export FRONTEND_REPLICAS="${FRONTEND_REPLICAS:-2}"
export BACKEND_REPLICAS="${BACKEND_REPLICAS:-2}"
export APP_VERSION="${APP_VERSION:-dev}"

mkdir -p "${RENDER_DIR}"
rm -f "${RENDER_DIR}"/*.yaml

envsubst < "${ROOT_DIR}/k8s/base/namespace.yaml" > "${RENDER_DIR}/00-namespace.yaml"
envsubst < "${ROOT_DIR}/k8s/base/backend.yaml" > "${RENDER_DIR}/10-backend-service.yaml"
envsubst < "${ROOT_DIR}/k8s/base/frontend.yaml" > "${RENDER_DIR}/20-frontend-service.yaml"
envsubst < "${ROOT_DIR}/k8s/base/ingress.yaml" > "${RENDER_DIR}/30-ingress.yaml"
envsubst < "${ROOT_DIR}/k8s/templates/backend-deployment.yaml" > "${RENDER_DIR}/40-backend-deployment.yaml"
envsubst < "${ROOT_DIR}/k8s/templates/frontend-deployment.yaml" > "${RENDER_DIR}/50-frontend-deployment.yaml"

echo "Rendered manifests into ${RENDER_DIR}"

