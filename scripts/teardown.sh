#!/usr/bin/env bash
# Usage: ./scripts/teardown.sh YOUR_PROJECT_ID us-central1 p2-gke-cluster
set -euo pipefail

PROJECT_ID="${1:?Pass project_id as arg 1}"
REGION="${2:-us-central1}"
CLUSTER="${3:-p2-gke-cluster}"

gcloud container clusters get-credentials "${CLUSTER}" \
  --region "${REGION}" --project "${PROJECT_ID}"

echo "==> Deleting Kubernetes resources..."
kubectl delete namespace p2-app --ignore-not-found=true

echo "==> Destroying Terraform infrastructure..."
cd terraform/envs/dev
terraform destroy -var="project_id=${PROJECT_ID}" -auto-approve

echo "Teardown complete."