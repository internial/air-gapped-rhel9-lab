#!/bin/bash
# 03_podman_deploy.sh — run on rhel-node1 as root (it switches to labuser)
set -euo pipefail

TAR="${1:?Usage: $0 /path/to/status-app.tar}"
USER=labuser

echo "==> ensure user exists"
id "$USER" >/dev/null 2>&1 || useradd -m "$USER"

echo "==> load image into rootless podman as $USER"
sudo -u "$USER" podman load -i "$TAR"

echo "==> run container"
sudo -u "$USER" podman rm -f status-app 2>/dev/null || true
sudo -u "$USER" podman run -d --name status-app -p 8080:8080 status-app:1.0

echo "==> generate systemd unit for persistence"
sudo -u "$USER" mkdir -p /home/$USER/.config/systemd/user
sudo -u "$USER" bash -c 'podman generate systemd --new --name status-app > ~/.config/systemd/user/container-status-app.service'
sudo -u "$USER" systemctl --user daemon-reload
sudo -u "$USER" systemctl --user enable --now container-status-app.service
loginctl enable-linger "$USER"

echo "==> test"
sudo -u "$USER" curl -s http://localhost:8080/
echo
echo "DONE. Reboot the VM and re-run curl to confirm auto-start."
