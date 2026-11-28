# 01 — Installation & Checkout SOP

## Purpose
Install RHEL 9 on two VMs, configure air-gapped networking, harden firewall/SELinux, and verify baseline.

## Prerequisites
- UTM installed; RHEL 9 ARM64 ISO; kickstart file `ks.cfg`.

## Steps

### 1. Create VMs
- UTM → New VM → Linux → use ISO. 2 CPU / 2 GB RAM / 12 GB disk.
- Attach `ks.cfg` as second CD (or pass `inst.ks=...`).
- Name them `rhel-node1`, `rhel-node2`. Repeat.

### 2. Register (while online)
```bash
sudo subscription-manager register
sudo subscription-manager attach --auto
```
Pass: `subscription-manager status` shows "Overall Status: Current".

### 3. Air-gap
- UTM: remove NAT adapter; add Host-Only adapter on both VMs.

### 4. Network (run on each node)
```bash
sudo bash scripts/01_network_setup.sh 192.168.50.10   # node1
sudo bash scripts/01_network_setup.sh 192.168.50.11   # node2
```

### 5. Firewall + SELinux
```bash
sudo bash scripts/02_firewall_setup.sh
```

## Pass/Fail Criteria
| Check | Expected | Result |
|---|---|---|
| `cat /etc/redhat-release` | RHEL 9.x | |
| `getenforce` | Enforcing | |
| `ping rhel-node2` (from node1) | 0% loss | |
| `ping 8.8.8.8` | 100% loss (air-gapped) | |
| `firewall-cmd --list-ports` | 22,8080,6443,10250/tcp | |
| `timedatectl` | UTC | |

## Screenshots to capture
- `cat /etc/redhat-release`
- `getenforce`
- `ip a` showing static IP
- failed `ping 8.8.8.8`

## Troubleshooting
See `docs/04_TROUBLESHOOTING.md` for real problems hit during this lab and their fixes (UTM clipboard, greyed-out installer tiles, ISO eject issues, CDN hangs, etc.).
