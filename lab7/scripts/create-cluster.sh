#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

VERSION="${1:-v1}"

if kind get clusters | grep -qx acs730; then
  echo "Cluster acs730 already exists."
else
  kind create cluster --name acs730 --config lab7/kind-cluster.yaml
fi

kubectl config use-context kind-acs730
kubectl apply -f lab7/k8s/namespace.yaml

echo "Cluster acs730 is ready for image version: $VERSION"
