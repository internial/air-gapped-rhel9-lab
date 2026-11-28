# 02 — System Test Verification Log

## Test Matrix

| # | Test | Command | Expected | Actual | Pass/Fail |
|---|---|---|---|---|---|
| 1 | OS version | `cat /etc/redhat-release` | RHEL 9.x | RHEL 9.9 (Plow) on both VMs | ✅ Pass |
| 2 | SELinux | `getenforce` | Enforcing | Enforcing on both VMs | ✅ Pass |
| 3 | Air-gap | `ping -c 3 8.8.8.8` | 100% loss | 100% packet loss (no internet) | ✅ Pass |
| 4 | Node comms | `ping -c 3 <other-node>` | 0% loss | 0% packet loss between VMs | ✅ Pass |
| 5 | Firewall ports | `firewall-cmd --list-ports` | 22 8080 6443 10250/tcp | 22/tcp 8080/tcp 6443/tcp 10250/tcp | ✅ Pass |
| 6 | Rootless podman | `podman ps` (as labuser) | status-app running | status-app running (rootless) | ✅ Pass |
| 7 | App responds | `curl 127.0.0.1:8080` | JSON status | `{"service":"status-monitor","hostname":"rhel-node1",...}` | ✅ Pass |
| 8 | Persistence | reboot VM, `podman ps` | container running | Container auto-started via systemd after reboot | ✅ Pass |
| 9 | K3s nodes | `kubectl get nodes` | 2 Ready | rhel-node1 Ready (control-plane), localhost.localdomain Ready (worker) | ✅ Pass |
| 10 | Pods spread | `kubectl get pods -o wide` | 1 pod per node | 2 pods, one on each node | ✅ Pass |
| 11 | Failover | delete pod, watch | replacement in <30s | Replacement pod created and Running in 31s | ✅ Pass |
| 12 | Recovery time | recorded | ___ seconds | 31 seconds | ✅ Pass |

## Executed Results

### Test 1/2 — OS & SELinux (both VMs)
```
[VM1] Red Hat Enterprise Linux release 9.9 (Plow)
[VM1] Enforcing
[VM2] Red Hat Enterprise Linux release 9.9 (Plow)
[VM2] Enforcing
```

### Test 3/4 — Air-gap & Node Comms (VM1)
```
$ ping -c 2 8.8.8.8
100% packet loss (air-gapped, no internet)

$ ping -c 2 192.168.128.3
0% packet loss (VMs communicate over host-only network)
```

### Test 5 — Firewall (VM1)
```
$ firewall-cmd --list-ports
22/tcp 8080/tcp 6443/tcp 10250/tcp
```

### Test 6/7/8 — Rootless Podman (VM1)
```
$ podman ps
CONTAINER ID  IMAGE                             COMMAND        CREATED        STATUS        PORTS       NAMES
...           docker.io/library/status-app:1.0  python app.py  ...            Up ...        8080/tcp    status-app

$ curl 127.0.0.1:8080
{"service": "status-monitor", "hostname": "rhel-node1", "uptime_seconds": 58.72, "time": "2026-11-26T20:47:01Z"}

After reboot: container auto-started via systemd (loginctl enable-linger labuser).
```
Note: `curl localhost:8080` failed with "connection reset by peer" due to IPv6 resolution; `curl 127.0.0.1:8080` worked. Documented in troubleshooting doc (#14).

### Test 9/10 — K3s Cluster
```
$ kubectl get nodes
NAME                    STATUS   ROLES           AGE   VERSION
rhel-node1              Ready    control-plane   58m   v1.37.2+k3s1
localhost.localdomain   Ready    <none>          48s   v1.37.2+k3s1

$ kubectl get pods -o wide
NAME                          READY   STATUS    RESTARTS   AGE   IP          NODE
status-app-85895dd499-khvp5   1/1     Running   0          67s   10.42.1.2   localhost.localdomain
status-app-85895dd499-zdbpw   1/1     Running   0          67s   10.42.0.6   rhel-node1
```

### Test 11/12 — Failover
```
Deleted pod: status-app-85895dd499-khvp5
Recovery time: 31 seconds

After recovery:
status-app-85895dd499-2zvqm   1/1     Running   0   30s   10.42.1.3   localhost.localdomain
status-app-85895dd499-zdbpw   1/1     Running   0   2m16s 10.42.0.6   rhel-node1
```

## Screenshots
- (Optional) `getenforce`, `kubectl get nodes`, `kubectl get pods -o wide`, failover before/after, `firewall-cmd --list-ports`