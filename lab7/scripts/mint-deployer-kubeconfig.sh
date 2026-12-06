#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="lab7"
SERVICE_ACCOUNT="lab7-deployer"
CONTEXT_NAME="lab7-deployer"
OUTPUT="${HOME}/.kube/lab7-deployer.conf"

mkdir -p "${HOME}/.kube"
chmod 700 "${HOME}/.kube"

SERVER="$(kubectl config view --raw --minify -o jsonpath='{.clusters[0].cluster.server}')"
CA_DATA="$(kubectl config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')"

if [[ -z "$SERVER" || -z "$CA_DATA" ]]; then
  echo "Could not retrieve Kubernetes server or CA certificate."
  exit 1
fi

TOKEN="$(kubectl -n "$NAMESPACE" create token "$SERVICE_ACCOUNT" --duration=24h)"

cat > "$OUTPUT" <<CONFIG
apiVersion: v1
kind: Config
clusters:
- name: acs730
  cluster:
    server: ${SERVER}
    certificate-authority-data: ${CA_DATA}
users:
- name: ${SERVICE_ACCOUNT}
  user:
    token: ${TOKEN}
contexts:
- name: ${CONTEXT_NAME}
  context:
    cluster: acs730
    namespace: ${NAMESPACE}
    user: ${SERVICE_ACCOUNT}
current-context: ${CONTEXT_NAME}
CONFIG

chmod 600 "$OUTPUT"

echo "Restricted deployer kubeconfig created: $OUTPUT"
echo "Token requested with a 24-hour lifetime."
