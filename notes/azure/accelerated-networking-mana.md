# Accelerated networking (MANA) on Rocky Linux 9

> Verified on: Rocky Linux 9.9 (`resf` 9-base 9.9.20261112) / Azure D2s_v6, 2026-11-24 · Status: Reviewed

## What it is
- Accelerated networking gives the VM **two NICs with the same MAC**:
  - `eth0` (`hv_netvsc`): the synthetic NIC, which always exists
  - `eth1` (`mana` on v6/v7 sizes, `mlx4/mlx5` on older hosts): the hardware fast path (VF), bonded
    transparently under `eth0`
- Azure can remove the VF at any time (host maintenance, a different host after a deallocate/start).

## Why it matters
- Microsoft: *"IP addresses are assigned only to the synthetic interface"*. If the VF gets the IP and the routes,
  traffic breaks whenever the data path leaves the VF, and the **VM agent goes unresponsive** (Run Command and every
  extension fail).
- On RHEL 9-family images this happens from the **second boot** unless `60-net.rules` is masked (ISS-016, ADR-034).

## How
```bash
# every Rocky 9 VM, before its 2nd boot (ADR-034); as root
ln -s /dev/null /etc/udev/rules.d/60-net.rules     # /etc overrides /usr/lib; /dev/null disables the rule
ls -lZ /etc/udev/rules.d/60-net.rules              # expect udev_rules_t (from rd.break: touch /.autorelabel)
```
| Piece | Role |
|---|---|
| `/usr/lib/udev/rules.d/10-azure-unmanaged-sriov.rules` (`azure-vm-utils` ≥ 0.6.0) | Marks the VF `NM_UNMANAGED=1` |
| `/etc/sysconfig/network-scripts/ifcfg-eth0` | Written by cloud-init **on every boot**: `DEVICE=eth0` + `HWADDR` |
| `/usr/lib/udev/rules.d/60-net.rules` → `rename_device` | Renames a NIC to the `DEVICE=` of an `ifcfg` with a matching MAC. **Also hits the VF** |
| `70-persistent-net.rules` (cloud-init) | Pins `eth0` by MAC **and** `DRIVERS=="hv_netvsc"`, so it's safe |

## Gotchas
- **Boot 1 is always fine.** cloud-init writes `ifcfg-eth0` after udev has named the NICs. Test the **second** boot.
- A failed udev rename aborts the **whole** event, so properties from other rules (`NM_UNMANAGED`) are lost
  (Bugzilla 1990786).
- Editing `ifcfg-eth0` doesn't last: cloud-init rewrites it on every boot.
- "Data path switched to/from VF" kernel lines 2–3 times per boot are **normal**.
- After a kernel update and **before the reboot**, check the **new** image by path (plain `lsinitrd` reads the running
  kernel's): `sudo lsinitrd /boot/initramfs-<new-version>.img | grep -E '60-net|rename_device'` → nothing.
  `sudo grubby --default-kernel` shows which kernel boots next. Verified 2026-11-24 (741.22.1 → 741.24.1): image clean,
  and the mask survived a `systemd-udev` upgrade.

## Verify / troubleshoot
```bash
# gw-01 / any Rocky VM, after every start (Run Command or SSH)
ip -br addr                     # eth1 UP, no address
ip route                        # default, 168.63.129.16, 169.254.169.254 all "dev eth0"
nmcli -t -f DEVICE,STATE device # eth1:unmanaged
udevadm info -q property /sys/class/net/eth1 | grep NM_UNMANAGED   # NM_UNMANAGED=1
journalctl -b | grep 'Failed to rename'                            # nothing
```
- History of every boot: `grep 'NetworkManager.*eth1' /var/log/messages`. "Wired connection 1" on `eth1` means the
  bug is back.

## Official docs
- How accelerated networking works: <https://learn.microsoft.com/azure/virtual-network/accelerated-networking-how-it-works>
- azure-vm-utils: <https://learn.microsoft.com/azure/virtual-machines/linux/azure-virtual-machine-utilities>
- MANA on Linux (minimum kernels): <https://learn.microsoft.com/azure/virtual-network/accelerated-networking-mana-linux>
- udev(7), systemd 252: <https://www.freedesktop.org/software/systemd/man/252/udev.html>
- Red Hat Bugzilla 1990786: <https://bugzilla.redhat.com/show_bug.cgi?id=1990786>
- (all verified 2026-11-24 via docs-verifier)

## Related
- ISS-016, ADR-034, ADR-025, ADR-026 · [`serial-console-rescue`](serial-console-rescue.md)
