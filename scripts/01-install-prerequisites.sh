#!/usr/bin/env bash
###############################################################################
# 01-install-prerequisites.sh
#
# Instalira sve alate potrebne za projekat na Ubuntu-u:
#   - Docker            (pokreće kind čvorove kao kontejnere)
#   - kubectl           (komunikacija sa Kubernetes klasterom)
#   - kind              (lokalni Kubernetes klaster "u Docker-u")
#   - Helm              (instalacija Prometheus/OpenCost Helm chart-ova)
#   - Terraform         (IaC definicija cloud infrastrukture)
#   - Infracost CLI     (procena troškova Terraform koda)
#   - jq                (parsiranje JSON izlaza za cost-report skriptu)
#
# Skripta je idempotentna - može se pokrenuti više puta bez štete
# (preskače alate koji su već instalirani).
###############################################################################
set -euo pipefail

log() { echo -e "\n>>> $1"; }

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "Ova skripta je namenjena Ubuntu/Linux sistemu." >&2
  exit 1
fi

log "Ažuriranje apt paketa..."
sudo apt-get update -y

log "Instalacija osnovnih alata (curl, git, jq, gnupg...)..."
sudo apt-get install -y curl git jq gnupg lsb-release ca-certificates \
  apt-transport-https software-properties-common wget

# --- Docker ---
if ! command -v docker &>/dev/null; then
  log "Instalacija Docker Engine-a..."
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
  echo "NAPOMENA: odjavi se i ponovo prijavi (ili pokreni 'newgrp docker') da bi docker komande radile bez sudo."
else
  log "Docker je već instaliran ($(docker --version))."
fi

# --- kubectl ---
if ! command -v kubectl &>/dev/null; then
  log "Instalacija kubectl-a..."
  KUBECTL_VERSION="$(curl -L -s https://dl.k8s.io/release/stable.txt)"
  curl -LO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
  chmod +x kubectl
  sudo mv kubectl /usr/local/bin/kubectl
else
  log "kubectl je već instaliran."
fi

# --- kind ---
if ! command -v kind &>/dev/null; then
  log "Instalacija kind-a..."
  KIND_VERSION="$(curl -s https://api.github.com/repos/kubernetes-sigs/kind/releases/latest | grep -m1 '"tag_name"' | cut -d '"' -f4)"
  curl -Lo ./kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-amd64"
  chmod +x ./kind
  sudo mv ./kind /usr/local/bin/kind
else
  log "kind je već instaliran ($(kind version))."
fi

# --- Helm ---
if ! command -v helm &>/dev/null; then
  log "Instalacija Helm-a..."
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
else
  log "Helm je već instaliran ($(helm version --short))."
fi

# --- Terraform (zvanični HashiCorp apt repozitorijum) ---
if ! command -v terraform &>/dev/null; then
  log "Instalacija Terraform-a..."
  wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | \
    sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg >/dev/null
  echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
    sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
  sudo apt-get update -y
  sudo apt-get install -y terraform
else
  log "Terraform je već instaliran ($(terraform version | head -n1))."
fi

# --- Infracost CLI (v2+, repo infracost/cli - stari infracost/infracost je zastareo) ---
if ! command -v infracost &>/dev/null; then
  log "Instalacija Infracost CLI-a..."
  curl -fsSL https://raw.githubusercontent.com/infracost/cli/main/scripts/install.sh | sh
else
  log "Infracost je već instaliran ($(infracost version 2>/dev/null || infracost --version))."
fi

log "Svi alati su instalirani. Verzije:"
docker --version || true
kubectl version --client 2>/dev/null || true
kind version || true
helm version --short || true
terraform version | head -n1 || true
infracost version 2>/dev/null || infracost --version || true

log "Sledeći korak: 'infracost auth login' (jednom - otvara browser i loguje CLI, besplatno)."
