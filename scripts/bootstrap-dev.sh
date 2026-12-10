#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

ISTIO_VERSION="1.32.1"

# Install Gateway API CRDs
kubectl apply --server-side \
  -f networking/gateway-api/crds/standard-install.yaml

# Configure Istio Helm repository
helm repo add istio \
  https://istio-release.r2.istio.io/charts --force-update

helm repo update istio

# Install Istio foundational resources
helm upgrade --install istio-base istio/base \
  --version "$ISTIO_VERSION" \
  --namespace istio-system \
  --create-namespace \
  --wait --timeout 5m

# Install Istio control plane
helm upgrade --install istiod istio/istiod \
  --version "$ISTIO_VERSION" \
  --namespace istio-system \
  --values components/istio/values.yaml \
  --wait --timeout 5m

# Wait for GatewayClass reconciliation
kubectl wait --for=condition=Accepted \
  gatewayclass/istio --timeout=120s

# Apply platform configuration
kubectl apply -k clusters/dev

# Verify Gateway readiness
kubectl wait --for=condition=Programmed \
  gateway/platform-gateway \
  -n platform-ingress --timeout=120s
