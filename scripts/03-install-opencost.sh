#!/usr/bin/env bash
###############################################################################
# 03-install-opencost.sh
# Instalira Prometheus (obavezna zavisnost) i OpenCost na lokalni klaster,
# radi praćenja potrošnje resursa kontejnera i procenjene cene te potrošnje.
###############################################################################
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
K8S_DIR="${SCRIPT_DIR}/../k8s"

echo ">>> Dodavanje Helm repozitorijuma..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add opencost https://opencost.github.io/opencost-helm-chart
helm repo update

echo ">>> Instalacija Prometheus-a (namespace: prometheus-system)..."
helm upgrade --install prometheus prometheus-community/prometheus \
  --namespace prometheus-system --create-namespace \
  -f "${K8S_DIR}/prometheus/values.yaml" \
  -f https://raw.githubusercontent.com/opencost/opencost/develop/kubernetes/prometheus/extraScrapeConfigs.yaml \
  --wait --timeout 5m

echo ">>> Čekanje da Prometheus server bude spreman..."
kubectl wait --for=condition=available deployment/prometheus-server \
  -n prometheus-system --timeout=180s

echo ">>> Instalacija OpenCost-a (namespace: opencost)..."
helm upgrade --install opencost opencost/opencost \
  --namespace opencost --create-namespace \
  -f "${K8S_DIR}/opencost/values.yaml" \
  --wait --timeout 5m

echo ">>> Čekanje da OpenCost pod bude spreman..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=opencost \
  -n opencost --timeout=180s

echo ">>> OpenCost je instaliran."
echo ">>> Sledeći korak: scripts/04-deploy-sample-workloads.sh, zatim scripts/05-open-dashboard.sh"
