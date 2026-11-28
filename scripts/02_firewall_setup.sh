#!/bin/bash
# 02_firewall_setup.sh — run on EACH node (as root)
set -euo pipefail

echo "==> opening required ports"
firewall-cmd --permanent --add-port=22/tcp
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --permanent --add-port=6443/tcp
firewall-cmd --permanent --add-port=10250/tcp
firewall-cmd --reload

echo "==> SELinux status (must be Enforcing)"
getenforce

echo "==> firewall rules"
firewall-cmd --list-all

echo "DONE. Test air-gap: ping 8.8.8.8 should FAIL."
