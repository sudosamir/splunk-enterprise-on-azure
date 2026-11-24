# 2026-11-24: Phase 1, ISS-016 fixed, gw-01 joins the tailnet

- **Phase:** 1, `gw-01` repair, Tailscale bootstrap (parts 1 and 2), tests, Auto-shutdown
- **Session goal:** close ISS-016: `gw-01` boots with `eth1` unconfigured and the agent *Ready*, also after a
  deallocate/start. **Reached.** Stretch (Tailscale) reached as well.

## What we did
- **Start:** lab check clean (`gw-01` deallocated, 2 of 33 vCPUs).
- **Docs check (docs-verifier):**
  - Microsoft: "IP addresses are assigned only to the synthetic interface".
  - `azure-vm-utils` ships a udev rule that marks the VF `NM_UNMANAGED`.
  - cloud-init applies the network config on every boot.
  - The "Data path switched" kernel lines are normal.
  - Microsoft's GRUB page covers RHEL 7/8 only.
- **Decision (Samir): Serial Console repair**, not recreate and not `az vm repair` (recorded in ISS-016).
- **Into the guest (no agent, no SSH, no password needed):**
  - Serial Console → Restart VM → `Esc` → GRUB.
  - Too many `Esc` presses landed on the `grub>` shell; `normal` brought the menu back.
  - `e` on the default entry → `rd.break` → `mount -o remount,rw /sysroot` → `chroot /sysroot`.
  - GRUB editing works with Secure Boot on.
- **Evidence from the guest's own logs:**
  - `azure-vm-utils` 0.7.0 and its rule are present. No NetworkManager profiles.
  - cloud-init rewrites `ifcfg-eth0` (with `HWADDR`) and `70-persistent-net.rules` (driver-aware) on every boot.
  - `/var/log/messages`: from boot 2 on, `Failed to rename network interface 3 from 'eth1' to 'eth0'`, then
    NetworkManager's "Wired connection 1" on `eth1`, a DHCP lease and the default route.
  - The renamer is RHEL's `60-net.rules` / `rename_device` (`initscripts-rename-device`), which matches the
    `ifcfg-eth0` `HWADDR` by MAC only.
  - The IP change was only the first reboot: boot 1 never had the problem.
- **Docs check 2:**
  - udev(7) documents the `/etc` → `/dev/null` mask.
  - Red Hat Bugzilla 1990786 is the same bug on RHEL 9.0. A systemd developer confirms that the failed rename
    discards `NM_UNMANAGED`.
- **Decisions (Samir):** mask `60-net.rules`, and no temporary password.
  - Fix: `ln -s /dev/null /etc/udev/rules.d/60-net.rules`, `touch /.autorelabel`, `reboot -f`.
- **Proof:**
  - Agent *Ready* 2 minutes after boot.
  - Run Command checks: `eth1` has no IP, all routes on `eth0`, `eth1` unmanaged, `NM_UNMANAGED=1`, no rename
    failures, mask labeled `udev_rules_t`, initramfs without `60-net.rules`.
  - Then a **deallocate/start**: `az vm start` returned in 43 s (in the morning it hung), agent *Ready*, same checks
    pass.
- **Surprise:** yesterday's bootstrap part 1 Run Command (marked Failed) **ran by itself at the first healthy boot**:
  `tailscale0` appeared, `/var/log/gw01-bootstrap.log` is dated 13:01. Harmless (no secrets, idempotent).
  - `az vm get-instance-view` lists no extensions even right after a Run Command.
- **ADR-034** (baseline for every Rocky 9 VM) written and accepted.
- **Tailscale part 1 report** (read-only Run Command):
  - Tailscale 1.104.7, `tailscaled` active and enabled, forwarding on, "Logged out".
  - MANA `0x00ba` with the `mana` / `mana_ib` modules.
  - 10 GB NVMe OS disk.
  - **firewalld inactive**, so no masquerade decision is needed.
- **Tailscale part 2:**
  - Auth key: one-off, 1 day, not ephemeral, `tag:subnet-router`. No "pre-approved" option is shown, because device
    approval is off.
  - `tailscale up` with the key, `--advertise-routes` and `--accept-dns=false`, typed in Run Command only.
  - Result: `gw-01` is managed by the tag, expiry disabled, **both routes auto-approved**.
- **Tests from the laptop (Tailscale = Windows app):**
  - `tailscale ping` is **direct** (`via <public IP>:41641`).
  - `ping 10.10.5.10` works (TTL 64 from Windows, 63 from WSL: one extra hop).
  - DNS: Windows `nslookup` asked the adapter's public resolver and failed, because it ignores the NRPT. `Resolve-DnsName`, WSL `getent`
    and WSL `nslookup` (through 10.255.255.254, WSL's DNS tunneling) return 10.10.5.10.
- **SSH:** `~/.ssh/config` Host entry `gw-01`, edited by Samir.
  - The host key fingerprint was checked against the Run Command output before `yes`.
  - `sshd -T`: `passwordauthentication no`, `pubkeyauthentication yes`, `permitrootlogin without-password`.
- **Auto-shutdown:** 01:00 UTC+4 daily, email notification 30 min before.
  - The quick test at 17:45 (saved 17:43) had not fired 3 minutes later. Samir skipped the test for now.
  - Stored values verified (`0100`, enabled).
- Explained Tailscale end to end at Samir's request:
  - the 100.64.0.0/10 shared address space (RFC 6598)
  - control plane vs data plane
  - netmap, direct vs DERP, forwarding + SNAT
  - a Mermaid diagram

## What I learned
- (Samir) "How to connect to an Azure VM directly without login and SSH, how to fix the eth problem, how to install
  Tailscale on it, and connecting from my laptop."

## Confusing / to revisit
- (Samir) Felt that sessions 05–06 were mostly copy-pasting scripts without getting the point. From next session:
  model first, short commands, Samir predicts or writes them.
- Tailscale connection forming: explained with a diagram at the end; revisit hands-on (`tailscale netcheck`,
  `tailscale status` details, DERP vs direct).
- Check answered: if the control plane is down, existing connections keep working (the netmap is cached; the data
  plane is peer-to-peer). Only joins, policy and route changes fail. A new Splunk VM behind the subnet router stays
  reachable.
- Still open:
  - why do `gw-01`'s SSH replies pass without a grant from the tag?
  - does `gw-01` rejoin the tailnet by itself after a deallocate/start? (Next session's start answers it.)
- Why did the 17:45 Auto-shutdown not fire (scheduler delay vs too short a lead time)?

## Problems
- ISS-016: `gw-01` agent unresponsive; MANA VF `eth1` got an IP (**Resolved**: RHEL `60-net.rules` renaming the VF;
  masked)
- Windows `nslookup` bypasses Tailscale's NRPT split DNS (a tool gotcha, not a lab fault; noted, no ISS)
- Auto-shutdown test with a 2-minute lead didn't fire within 3 minutes (untested; carried over)

## Decisions
- Serial Console repair; mask `60-net.rules`; no temporary password (all in ISS-016)
- ADR-034: Rocky Linux 9 on accelerated networking: mask 60-net.rules before the second boot (**Accepted**)
- Auto-shutdown at 01:00 UTC+4 (ADR-027 applied; the first-trigger test is still open)
- TODO (phase 6): `PermitRootLogin no` as part of one SSH baseline for every node

## Notes written or updated
- `notes/azure/serial-console-rescue.md` (new, Draft)
- `notes/azure/accelerated-networking-mana.md` (new, Draft)
- `notes/linux/tailscale-tailnet-policy.md` (control plane vs data plane, Windows DNS test, verified items)

## Lab state at end of session
- Running VMs: none (`gw-01` deallocated, verified) · vCPU usage: 2 of 33 · Anything billing: OS disk, `pip-gw-01`,
  DNS zone (≈ $5.35/month). Today `gw-01` ran about 6.5 h (≈ $0.80).

## Next steps
1. Start `gw-01`: does it rejoin the tailnet by itself? Re-run the ADR-034 post-start check.
2. Auto-shutdown: test with a lead of more than 10 minutes until `PowerState/deallocated`; tag the schedule resource
   (ADR-022).
3. `scripts/` lab start/stop/status by tag, with the ADR-034 post-start check.
4. Hands-on Tailscale revisit: `tailscale netcheck`, direct vs DERP, MagicDNS vs split DNS, the two open Checks.
5. ADR-034 TODO (phase 2): how the mask is applied at VM creation.
