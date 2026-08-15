#!/usr/bin/env bash
###############################################################################
# 06-cost-report.sh
# Ispisuje brz tekstualni izveštaj o proceni troška po namespace-u za
# zadati period, koristeći OpenCost REST API.
#
# Pokreni u DRUGOM terminalu (dok scripts/05-open-dashboard.sh radi
# port-forward), ili sam pokreni port-forward na API portu:
#   kubectl port-forward -n opencost svc/opencost 9003:9003
#
# Upotreba:
#   ./scripts/06-cost-report.sh [period]     npr. 06-cost-report.sh 7d
###############################################################################
set -euo pipefail

OPENCOST_API="${OPENCOST_API:-http://localhost:9003}"
WINDOW="${1:-1d}"

echo ">>> Procenjeni trošak po namespace-u za period: ${WINDOW}"
echo ">>> (izvor: ${OPENCOST_API}/allocation/compute)"
echo

curl -s "${OPENCOST_API}/allocation/compute?window=${WINDOW}&aggregate=namespace" \
  | jq -r '
      .data[0]
      | to_entries[]
      | [.key, (.value.cpuCost + .value.ramCost + .value.pvCost + .value.networkCost)]
      | @tsv
    ' \
  | awk -F'\t' 'BEGIN {printf "%-25s %s\n", "NAMESPACE", "PROCENJENI TROSAK (USD)"} {printf "%-25s %.4f\n", $1, $2}'
