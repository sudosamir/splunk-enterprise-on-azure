#!/bin/bash
# infra/tailscale/gw-01-bootstrap.sh: gw-01 bootstrap, part 1 of 2 (contains NO secrets).
#
# Run as root with Azure Run Command (ADR-024; no SSH exists yet):
#   Portal > Virtual machines > gw-01 > Operations > Run command > RunShellScript > paste this file > Run
#   Keep this file ASCII-only: it is pasted into a portal field (ISS-019).
# Does:
#   1. Kernel IP forwarding for the subnet router (Tailscale KB 1019, ADR-028)
#   2. Tailscale from the official RHEL 9 repo (pkgs.tailscale.com), starts tailscaled
#   3. Prints the ADR-025 first-boot checks (kernel, agent packages, MANA, NVMe) and the firewalld state
# Part 2 (`tailscale up` with the one-off tagged auth key) is typed only in the portal, never stored
# (ADR-032, docs/architecture/network.md).
# Mutating on gw-01; idempotent (safe to run again). Run Command returns only the last 4,096 bytes of output,
# so dnf output goes to the log file and the checks print last.
set -euo pipefail
LOG=/var/log/gw01-bootstrap.log
trap 'echo "FAILED at line $LINENO; last lines of $LOG:"; tail -n 20 "$LOG"' ERR

# 1. IP forwarding
cat > /etc/sysctl.d/99-tailscale.conf <<'EOF'
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF
sysctl -q -p /etc/sysctl.d/99-tailscale.conf

# 2. Tailscale (official repo; dnf -y also accepts the repo's GPG key)
dnf -y install dnf-plugins-core >>"$LOG" 2>&1
dnf config-manager --add-repo https://pkgs.tailscale.com/stable/rhel/9/tailscale.repo >>"$LOG" 2>&1
dnf -y install tailscale >>"$LOG" 2>&1
systemctl enable --now tailscaled >>"$LOG" 2>&1

# 3. Report
echo "== Tailscale =="
tailscale version
echo "tailscaled: $(systemctl is-active tailscaled)"
echo "ip_forward: $(sysctl -n net.ipv4.ip_forward)  ipv6 forwarding: $(sysctl -n net.ipv6.conf.all.forwarding)"

echo "== First-boot checks (ADR-025) =="
echo "kernel: $(uname -r)  (MANA needs >= 5.14.0-570.52.1.el9_6)"
rpm -q WALinuxAgent cloud-init azure-vm-utils || true
echo "-- Microsoft PCI devices (vendor 0x1414; MANA = device 0x00ba):"
for d in /sys/bus/pci/devices/*; do
  if [ "$(cat "$d/vendor")" = "0x1414" ]; then echo "   $(basename "$d") device=$(cat "$d/device")"; fi
done
echo "-- mana kernel modules:"; lsmod | grep -E '^mana' || echo "   (none loaded)"
echo "-- interfaces:"; ip -br link
echo "-- NetworkManager devices:"; nmcli -t -f DEVICE,TYPE,STATE device || true
echo "-- udev rules for the MANA VF:"
ls /usr/lib/udev/rules.d/ /etc/udev/rules.d/ 2>/dev/null | grep -i -E 'azure|sriov' || echo "   (none found)"
echo "-- disks (NVMe expected):"; lsblk -d -o NAME,SIZE,TRAN,MODEL

echo "== firewalld (KB 1019 masquerade note) =="
if systemctl is-active --quiet firewalld; then
  echo "firewalld active; zones:"; firewall-cmd --get-active-zones
  echo "masquerade in default zone: $(firewall-cmd --query-masquerade || true)"
else
  echo "firewalld: $(systemctl is-active firewalld 2>/dev/null || true) (not running)"
fi
echo "== done; dnf log: $LOG =="
