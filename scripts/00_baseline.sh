#!/bin/bash
# 00_baseline.sh — run on BOTH VMs as labuser. Sets timezone, firewall, sudo.
set -euo pipefail

echo "==> UTC timezone"
sudo timedatectl set-timezone UTC

echo "==> firewall ports"
sudo firewall-cmd --permanent --add-port=22/tcp
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --permanent --add-port=6443/tcp
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --reload

echo "==> passwordless sudo for labuser"
echo "labuser ALL=(ALL) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/labuser >/dev/null
sudo chmod 440 /etc/sudoers.d/labuser

echo "==> verification"
echo "OS:      $(cat /etc/redhat-release)"
echo "SELinux: $(getenforce)"
echo "Ports:   $(sudo firewall-cmd --list-ports)"
echo "TZ:      $(timedatectl show -p Timezone --value)"
echo "DONE."
