#!/usr/bin/env bash
###############################################################################
# 04-deploy-sample-workloads.sh
# Postavlja demo aplikacije u dva "tima" (namespace-a) sa različitim
# zahtevima za resurse, da bi se u OpenCost dashboard-u videla razlika
# u ceni po timu/namespace-u.
###############################################################################
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKLOADS_DIR="${SCRIPT_DIR}/../k8s/workloads"

echo ">>> Kreiranje namespace-ova..."
kubectl apply -f "${WORKLOADS_DIR}/namespaces.yaml"

echo ">>> Deploy frontend workload-a (team-frontend)..."
kubectl apply -f "${WORKLOADS_DIR}/frontend-deployment.yaml"

echo ">>> Deploy backend workload-a (team-backend)..."
kubectl apply -f "${WORKLOADS_DIR}/backend-deployment.yaml"

echo ">>> Status podova:"
kubectl get pods -n team-frontend
kubectl get pods -n team-backend

echo ">>> Sačekaj par minuta da Prometheus prikupi metrike pre otvaranja dashboard-a."
