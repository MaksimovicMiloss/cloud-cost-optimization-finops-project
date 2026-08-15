#!/usr/bin/env bash
###############################################################################
# 99-teardown.sh
# Briše lokalni kind klaster i sve što je na njemu instalirano (Prometheus,
# OpenCost, demo workload-i). Terraform infrastrukturu ovo NE dira.
###############################################################################
set -euo pipefail

CLUSTER_NAME="finops-lab"

read -rp "Ovo će obrisati kind klaster '${CLUSTER_NAME}'. Nastaviti? [y/N] " confirm
if [[ "${confirm}" =~ ^[Yy]$ ]]; then
  kind delete cluster --name "${CLUSTER_NAME}"
  echo ">>> Klaster obrisan."
else
  echo ">>> Otkazano."
fi
