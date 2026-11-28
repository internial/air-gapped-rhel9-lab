#!/bin/bash
# 01_network_setup.sh — run on EACH node.
# Usage: sudo bash 01_network_setup.sh 192.168.50.10   (or .11)
set -euo pipefail

IP="${1:?Usage: $0 <ip> e.g. 192.168.50.10}"
HOSTNAME="$( [ "$IP" = "192.168.50.10" ] && echo rhel-node1 || echo rhel-node2 )"
OTHER_IP="$( [ "$IP" = "192.168.50.10" ] && echo 192.168.50.11 || echo 192.168.50.10 )"
OTHER_NAME="$( [ "$IP" = "192.168.50.10" ] && echo rhel-node2 || echo rhel-node1 )"

echo "==> setting hostname $HOSTNAME"
hostnamectl set-hostname "$HOSTNAME"

echo "==> configuring static IP $IP/24 on eth0"
nmcli con mod eth0 ipv4.addresses "$IP/24" ipv4.gateway 192.168.50.1 ipv4.dns 192.168.50.1 ipv4.method manual
nmcli con up eth0

echo "==> writing /etc/hosts"
grep -q "rhel-node1" /etc/hosts || cat >> /etc/hosts <<EOF
192.168.50.10 rhel-node1
192.168.50.11 rhel-node2
EOF

echo "==> UTC time"
timedatectl set-timezone UTC

echo "DONE. Verify with: ip a | grep $IP ; ping $OTHER_NAME"
