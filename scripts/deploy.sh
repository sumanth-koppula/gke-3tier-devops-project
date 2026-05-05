#!/usr/bin/env bash
# Usage: ./scripts/deploy.sh YOUR_PROJECT_ID us-central1 p2-gke-cluster
set -euo pipefail

PROJECT_ID="${1:?Pass project_id as arg 1}"
REGION="${2:-us-central1}"
CLUSTER="${3:-p2-gke-cluster}"

echo "==> Getting cluster credentials..."
gcloud container clusters get-credentials "${CLUSTER}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}"

echo "==> Applying Kustomize overlay (dev)..."
kubectl apply -k kubernetes/overlays/dev

echo "==> Waiting for deployments..."
kubectl rollout status deployment/frontend -n p2-app --timeout=120s
kubectl rollout status deployment/backend  -n p2-app --timeout=120s

echo ""
echo "==> Pod status:"
kubectl get pods -n p2-app

echo ""
echo "==> Ingress (may take 2-3 min for GCP to assign IP):"
kubectl get ingress -n p2-app