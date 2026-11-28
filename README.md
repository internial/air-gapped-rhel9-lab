# Air-Gapped RHEL 9 System Integration & Container Test Lab

End-to-end system integration, offline Linux administration, container orchestration, and formal test verification in a disconnected (air-gapped) environment. Built on Apple Silicon using local virtualization.

## Architecture
```
macOS host (build workstation)
  |-- Docker build --> status-app:1.0 --> status-app.tar (offline transfer)
  |
  +-- UTM (host-only switch 192.168.50.0/24, no internet)
        |-- rhel-node1  192.168.50.10  (control plane + app host)
        |-- rhel-node2  192.168.50.11  (worker node)
```
Zero external internet routing. Software enters only via virtual media (tar/ISO).

## Tech Stack
- Virtualization: UTM (ARM64)
- OS: Red Hat Enterprise Linux 9 (no-cost Developer subscription)
- Networking/Security: nmcli, firewalld, SSH, SELinux (Enforcing)
- Containers: Docker (build), Podman (rootless), systemd
- Orchestration: K3s (kubectl), containerd
- Automation/Docs: Bash, Markdown SOPs/test logs/root-cause reports

## Phases
1. Offline OS install + baseline checkout (LVM, static IP, firewall, SELinux)
2. Offline image build (Docker) + rootless Podman deployment with systemd persistence
3. Air-gapped K3s cluster (server + agent) + 2-replica workload + failover verification
4. Formal engineering docs (SOP, test verification log, root-cause report)

## Repository Layout
```
app/          # Python status service + Dockerfile
manifests/    # Kubernetes manifests (Deployment + Service)
scripts/      # 01..06 automation scripts
docs/         # 01 SOP, 02 test log, 03 root-cause report, 04 troubleshooting
ks.cfg        # Unattended RHEL 9 kickstart
```

## Quick Start
See `docs/01_INSTALLATION_AND_CHECKOUT_SOP.md`.

## Resume Bullet
Air-Gapped RHEL 9 System Integration & Container Test Lab | RHEL 9, Docker, Podman, Kubernetes (kubectl), Bash
Provisioned and configured a multi-node, air-gapped Red Hat Enterprise Linux (RHEL 9) environment from ISO media using minimal install baselines, custom LVM partitioning, and static host-only network isolation.
Packaged application images offline with Docker, transferred archives via virtual media, and deployed rootless Podman containers managed by systemd under enforcing SELinux policies.
Deployed an offline two-node K3s cluster and executed kubectl operations (apply, get, logs, delete) to validate multi-node workload orchestration and automated pod failover.
Authored formal installation procedures (SOPs), test verification logs, and root-cause failure reports to validate system readiness and document corrective actions.
