#!/bin/bash
set -euo pipefail

ENV="${1:-dev}"
RELEASE_NAME="webapp-${ENV}"
CHART_PATH="./charts/webapp"
VALUES_FILE="./environments/${ENV}/values.yaml"
NAMESPACE="default"

echo "========================================"
echo " Deploying to: $ENV environment"
echo " Release name : $RELEASE_NAME"
echo "========================================"

if [ ! -f "$VALUES_FILE" ]; then
  echo "ERROR: Values file not found: $VALUES_FILE"
  exit 1
fi

helm upgrade --install "$RELEASE_NAME" "$CHART_PATH" \
  -f "$VALUES_FILE" \
  --namespace "$NAMESPACE" \
  --create-namespace \
  --wait \
  --timeout 3m

echo "Finding deployment for release: $RELEASE_NAME"
DEPLOYMENT_NAME=$(kubectl get deployments -n "$NAMESPACE" \
  -l app.kubernetes.io/instance="$RELEASE_NAME" \
  -o jsonpath='{.items[0].metadata.name}')

if [ -z "$DEPLOYMENT_NAME" ]; then
  echo "ERROR: No deployment found for release $RELEASE_NAME"
  helm list -n "$NAMESPACE"
  kubectl get deployments -n "$NAMESPACE"
  exit 1
fi

echo "Verifying rollout for deployment: $DEPLOYMENT_NAME"
if kubectl rollout status deployment/"$DEPLOYMENT_NAME" -n "$NAMESPACE" --timeout=120s; then
  echo "SUCCESS: $ENV deployment complete!"
  kubectl get pods -n "$NAMESPACE" -l app.kubernetes.io/instance="$RELEASE_NAME"
else
  echo "FAILURE: Rollout failed — triggering rollback"
  helm rollback "$RELEASE_NAME" -n "$NAMESPACE"
  echo "Rollback complete"
  exit 1
fi