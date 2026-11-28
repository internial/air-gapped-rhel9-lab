# 04 — Troubleshooting & Lessons Learned

Real problems hit during this lab and how they were resolved. Documented for future reference and resume/interview discussion.

**Status legend:** ✅ Resolved | ⚠️ Open/Pending

## VM / UTM issues

| # | Problem | Status | Root cause | Fix |
|---|---|---|---|---|
| 1 | Clipboard (Cmd+V) does nothing in VM | ⚠️ Partial | RHEL doesn't ship spice-vdagent; Apple backend doesn't support clipboard sharing | Install spice-vdagent + enable "Clipboard Sharing" (works on QEMU backend only; Apple backend unsupported) |
| 2 | Installer tiles greyed out / unclickable | ✅ Resolved | Installation Destination not saved (disk not selected) | Re-select disk → Automatic → Done; tiles unlock |
| 3 | "Connect to Red Hat" / "System Purpose" / "Insights" warnings block "Begin Installation" | ✅ Resolved | Optional tiles show ⚠️ until visited | Click each → set or skip → Done |
| 4 | VM boots back into installer after "Reboot System" | ✅ Resolved | ISO still attached as CD/USB | Stop VM → Edit → Drives → remove ISO → Save → Start |
| 5 | "Device is locked, force not specified" when ejecting ISO | ✅ Resolved | Guest has CD mounted (locked) | Stop VM first, then remove drive in settings |
| 6 | Installer extremely laggy / unresponsive | ✅ Resolved | Resource contention (VM1 + VM2 + host) + Boot ISO network fetch | Stop other VMs, bump RAM to 2048 MiB, close heavy apps, wait 8–10 min |
| 7 | "Configuring rootfiles" hangs for 40+ min | ✅ Resolved | Red Hat CDN throttling / transient package issue | Stop VM, retry install; or switch to DVD ISO (fully offline) |
| 8 | No paste into VM terminal | ✅ Resolved | UTM Apple backend doesn't support input keystroke; no spice-vdagent | Use scp or curl one-liner; install spice-vdagent for permanent fix |
| 9 | Can't find ISO in file picker | ✅ Resolved | ISO in `~/lab/iso/` (outside project folder) | Use Cmd+Shift+G → paste full path; or symlink `lab` into project folder |
| 10 | Shared directory read-only / fiddly | ✅ Resolved | VirtFS needs guest-side mount | Skip shared dir; use scp/curl instead |
| 11 | RHEL registration required post-install | ✅ Resolved | RHEL needs free Developer subscription activation | `subscription-manager register && attach --auto` |
| 12 | Kickstart hostname hardcoded to rhel-node1 | ✅ Resolved | ks.cfg used for both VMs without parameterization | Fix after install: `sudo hostnamectl set-hostname rhel-node2` |
| 13 | `systemctl --user` fails with "failed to connect to bus: no medium found" | ✅ Resolved | D-Bus session bus not available in non-interactive/SSH contexts; `XDG_RUNTIME_DIR` not set | Set `export XDG_RUNTIME_DIR=/run/user/$(id -u)` before running systemctl --user commands |
| 14 | Podman container running but `curl localhost:8080` returns "connection reset by peer" | ⚠️ Open | App process inside container not responding (possible port-binding or process crash); rootless podman networking on RHEL can be finicky | Check `podman logs`, `podman exec ... ps aux`, port mapping; force-remove and recreate container; if persistent, debug with `podman exec` into container |
| 15 | `podman` command not found after install | ✅ Resolved | dnf install didn't commit (transaction error or installed on wrong VM) | Reinstall with `sudo dnf install -y podman`, verify `podman --version` before switching networks |
| 16 | Hostname/IP changes when switching between NAT and Host Only networks | ✅ Resolved | UTM assigns different subnets per network mode | Note current IP after each network change; update scp commands accordingly |
| 17 | scp "No route to host" / "Connection timed out" | ✅ Resolved | VMs on different subnets or VM not running | Verify both VMs on same network; check `ip a` on each VM; ensure VM is running |
| 18 | Can't copy-paste into UTM VM (Apple backend) | ⚠️ Open | Apple Virtualization backend doesn't support input keystroke; RHEL lacks spice-vdagent | Use scp or curl one-liner; install spice-vdagent + enable Clipboard Sharing for permanent fix (QEMU backend only) |

## RHEL / OS issues

| # | Problem | Status | Root cause | Fix |
|---|---|---|---|---|
| 19 | RHEL registration required post-install | ✅ Resolved | RHEL needs free Developer subscription activation | `subscription-manager register && attach --auto` |
| 20 | Kickstart hostname hardcoded to rhel-node1 | ✅ Resolved | ks.cfg used for both VMs without parameterization | Fix after install: `sudo hostnamectl set-hostname rhel-node2` |
| 21 | Boot ISO network fetch slow/hanging | ✅ Resolved | Red Hat CDN throttles package downloads | Use DVD ISO (12 GB, fully offline) for reliable, fast installs |

## Key lessons learned

1. **The Boot ISO's network fetch is the biggest pain point.** For air-gapped labs, the DVD ISO (fully offline) is faster and more reliable once downloaded.
2. **Eject the ISO immediately after install** — otherwise the VM boots back into the installer.
3. **Stop other VMs during install** — resource contention makes the RHEL installer unusable.
4. **Install spice-vdagent early** — clipboard sharing saves enormous time for the rest of the lab.
5. **Kickstart (ks.cfg) eliminates GUI clicking** but still needs the network fetch (or DVD ISO) for packages.
6. **Use consistent credentials** (`labuser` / same password) across all VMs to simplify scp/SSH.
7. **Document problems as they happen** — they become valuable troubleshooting experience for interviews.
8. **Apple Virtualization backend doesn't support clipboard sharing** — use QEMU backend if copy-paste is needed, or use scp/curl workarounds.