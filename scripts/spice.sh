#!/bin/bash
# spice.sh — enable clipboard sharing in UTM (run once per VM)
set -euo pipefail
sudo dnf install -y spice-vdagent
sudo systemctl enable --now spice-vdagentd
echo "DONE. Now enable 'Clipboard Sharing' in UTM settings and reboot the VM."
