#!/usr/bin/env bash
# Usage: ./scripts/build-push.sh YOUR_PROJECT_ID us-central1
set -euo pipefail

PROJECT_ID="${1:?Pass project_id as arg 1}"
REGION="${2:-us-central1}"
REPO="p2-repo"
REGISTRY="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}"

echo "==> Authenticating Docker with Artifact Registry..."
gcloud auth configure-docker "${REGION}-docker.pkg.dev" --quiet

echo "==> Creating Artifact Registry repository (idempotent)..."
gcloud artifacts repositories create "${REPO}" \
  --repository-format=docker \
  --location="${REGION}" \
  --description="P2 GKE 3-Tier App" \
  --project="${PROJECT_ID}" 2>/dev/null || true

TAG=$(git rev-parse --short HEAD 2>/dev/null || echo "latest")

for SERVICE in frontend backend; do
  IMAGE="${REGISTRY}/${SERVICE}:${TAG}"
  echo ""
  echo "==> Building ${SERVICE} → ${IMAGE}"
  docker build -t "${IMAGE}" "./${SERVICE}"
  docker push "${IMAGE}"
  docker tag "${IMAGE}" "${REGISTRY}/${SERVICE}:latest"
  docker push "${REGISTRY}/${SERVICE}:latest"
  echo "✓ ${SERVICE} pushed"
done

echo ""
echo "All images pushed. Tag: ${TAG}"