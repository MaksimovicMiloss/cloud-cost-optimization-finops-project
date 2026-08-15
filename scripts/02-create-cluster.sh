#!/usr/bin/env bash
###############################################################################
# 02-create-cluster.sh
# Kreira lokalni Kubernetes klaster pomoću kind-a (Kubernetes IN Docker).
###############################################################################
set -euo pipefail

CLUSTER_NAME="finops-lab"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIND_CONFIG="${SCRIPT_DIR}/../k8s/kind/kind-config.yaml"

if kind get clusters 2>/dev/null | grep -qx "${CLUSTER_NAME}"; then
  echo ">>> Klaster '${CLUSTER_NAME}' već postoji, preskačem kreiranje."
else
  echo ">>> Kreiranje kind klastera '${CLUSTER_NAME}'..."
  kind create cluster --name "${CLUSTER_NAME}" --config "${KIND_CONFIG}"
fi

echo ">>> Info o klasteru:"
kubectl cluster-info --context "kind-${CLUSTER_NAME}"

echo ">>> Čvorovi:"
kubectl get nodes -o wide
