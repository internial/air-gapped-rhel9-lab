#!/bin/bash
# 04_k3s_server_install.sh — run on rhel-node1 (server/control-plane) as root
set -euo pipefail

BUNDLE_DIR="${1:?Usage: $0 /path/to/k3s-bundle-dir}"
# bundle dir must contain: k3s, k3s-airgap-images-*.tar, install.sh

echo "==> stage airgap images"
mkdir -p /var/lib/rancher/k3s/agent/images
cp "$BUNDLE_DIR"/k3s-airgap-images-*.tar /var/lib/rancher/k3s/agent/images/

echo "==> stage binary"
install -m 755 "$BUNDLE_DIR"/k3s /usr/local/bin/k3s

echo "==> install k3s server (offline)"
cd "$BUNDLE_DIR"
INSTALL_K3S_SKIP_DOWNLOAD=true INSTALL_K3S_EXEC="server --disable traefik" ./install.sh

echo "==> wait for node ready"
sleep 10
kubectl get nodes

echo "==> node token (copy for agent install):"
cat /var/lib/rancher/k3s/server/node-token
echo
echo "DONE."
