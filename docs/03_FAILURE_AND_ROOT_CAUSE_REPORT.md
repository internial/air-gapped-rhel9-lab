# 03 — Failure & Root Cause Report

## Scenario (simulated deficiency)
Blocked internal firewall port 10250 on rhel-node2 (worker node), causing K3s node communication timeout and node NotReady state.

## Symptoms
- `kubectl get nodes` shows rhel-node2 (localhost.localdomain) as `NotReady`.
- Pods scheduled on node2 stuck in `Pending`/`Unknown`.
- Kubelet logs show connection timeout to API server / node port.

## Root Cause Isolation Steps
1. Confirmed node2 unreachable on 10250: `nc` not available, used `timeout 3 bash -c 'echo > /dev/tcp/192.168.128.2/10250'` → failed.
2. Checked firewall: `firewall-cmd --list-ports` → 10250/tcp missing on VM2.
3. Confirmed SELinux not the cause: `ausearch -m avc -ts recent` → no denials.
4. Confirmed network path OK: `ping 192.168.128.2` succeeded (0% packet loss).

## Root Cause
Firewall rule for port 10250/tcp was removed (simulated misconfiguration), blocking Kubelet communication between the worker node and the control plane.

## Corrective Action
```bash
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --reload
```
Node returned to Ready within ~30s; pods rescheduled.

## Procedure Update
- Added port 10250/tcp to standard firewall script (`scripts/02_firewall_setup.sh`).
- Added verification step to SOP: confirm all four ports present before K3s install.
- Added pre-flight check to test log (Test #5).

## Lessons Learned
- Firewall changes must be validated against the full required port list, not just SSH.
- Node-level port blocks manifest as NotReady, not as app errors — check `kubectl get nodes` first.
- In an air-gapped environment, a missing firewall rule is harder to diagnose because you can't look up error codes online — always check `firewall-cmd --list-ports` first.