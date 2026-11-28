#!/bin/bash
# 05_k3s_agent_install.sh — run on rhel-node2 (agent/worker) as root
set -euo pipefail

BUNDLE_DIR="${1:?Usage: $0 /path/to/k3s-bundle-dir}"
SERVER_IP="${2:?Usage: $0 <bundle-dir> <server-ip> <token>}"
TOKEN="${3:?Usage: $0 <bundle-dir> <server-ip> <token>}"

echo "==> stage airgap images"
mkdir -p /var/lib/rancher/k3s/agent/images
cp "$BUNDLE_DIR"/k3s-airgap-images-*.tar /var/lib/rancher/k3s/agent/images/

echo "==> stage binary"
install -m 755 "$BUNDLE_DIR"/k3s /usr/local/bin/k3s

echo "==> join cluster (offline)"
cd "$BUNDLE_DIR"
K3S_URL="https://${SERVER_IP}:6443" K3S_TOKEN="$TOKEN" INSTALL_K3S_SKIP_DOWNLOAD=true ./install.sh

echo "DONE. On server run: kubectl get nodes"
