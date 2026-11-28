# Air-Gapped RHEL 9 System Integration & Container Test Lab

End-to-end system integration, offline Linux administration, container orchestration, and formal test verification in a disconnected (air-gapped) environment. Built on Apple Silicon using local virtualization.

## Architecture
```
macOS host (build workstation)
  |-- Docker build --> status-app:1.0 --> status-app.tar (offline transfer)
  |
  +-- UTM (host-only switch 192.168.128.0/24, no internet)
        |-- rhel-node1  192.168.128.2  (control plane + app host)
        |-- rhel-node2  192.168.128.3  (worker node)
```
Zero external internet routing. Software enters only via virtual media (tar/ISO).

## Tech Stack
- Virtualization: UTM (ARM64)
- OS: Red Hat Enterprise Linux 9 (no-cost Developer subscription)
- Networking/Security: nmcli, firewalld, SSH, SELinux (Enforcing)
- Containers: Docker (build), Podman (rootless), systemd
- Orchestration: K3s (kubectl), containerd
- Automation/Docs: Bash, Markdown SOPs/test logs/root-cause reports

## What was done
- Provisioned two RHEL 9 VMs from ISO with minimal install, custom LVM, and static host-only networking.
- Hardened both nodes: firewalld (ports 22/8080/6443/10250), SELinux enforcing, UTC time sync.
- Built a Python status app with Docker on macOS, exported it offline as a tar archive.
- Deployed the app as a rootless Podman container managed by systemd on VM1.
- Installed an offline two-node K3s cluster (server on VM1, agent on VM2) with containerd image import.
- Deployed a 2-replica workload spread across both nodes and verified automated pod failover (31s recovery).
- Authored SOPs, test verification logs, root-cause failure reports, and a troubleshooting guide.

## Repository Layout
```
app/          # Python status service + Dockerfile
manifests/    # Kubernetes manifests (Deployment + Service)
scripts/      # 00..06 automation scripts
docs/         # 01 SOP, 02 test log, 03 root-cause report, 04 troubleshooting
ks.cfg        # Unattended RHEL 9 kickstart
screenshots/  # Verification screenshots
```

## Quick Start
See `docs/01_INSTALLATION_AND_CHECKOUT_SOP.md`.