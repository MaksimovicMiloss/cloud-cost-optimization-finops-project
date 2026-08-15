#!/usr/bin/env bash
###############################################################################
# 05-open-dashboard.sh
# Port-forward-uje OpenCost servis i otvara dashboard u pretraživaču.
#   UI:  http://localhost:9090
#   API: http://localhost:9003
###############################################################################
set -euo pipefail

echo ">>> Port-forward OpenCost servisa (Ctrl+C da prekineš)..."
echo ">>> Dashboard će biti dostupan na: http://localhost:9090"

( sleep 3 && command -v xdg-open &>/dev/null && xdg-open "http://localhost:9090" >/dev/null 2>&1 ) &

kubectl port-forward --namespace opencost service/opencost 9003 9090
