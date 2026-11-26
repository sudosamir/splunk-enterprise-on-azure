# Runbook: start and stop the lab

> Last run: start 2026-11-25 (`gw-01` only); stop 2026-11-26 with `splk-sa-01` and `gw-01` (`splk-sa-01` first,
> gateway last, "OK 0 lab VMs left running")

## Purpose
- Start the lab VMs for a session, **deallocate** them at the end, and prove that nothing is left running.

## Prerequisites
- Laptop (WSL), in the repo root: `az` (logged in), `jq`, `ssh`, `column`.
- Windows Tailscale app connected. The lab has no other SSH path than the tailnet.
- An `~/.ssh/config` `Host` entry with the VM's name (`ssh gw-01` works without a password prompt).
- VMs tagged `project=splunk-lab`, the gateway also `role=gateway`. The scripts skip VMs without the tag.
- **Cost:** `gw-01` bills $0.121/h while running. Disks and `pip-gw-01` bill in every state.

## Start
```bash
# laptop (WSL), read-only: what runs now?
scripts/lab-status.sh

# laptop (WSL), read-only: what would be started?
scripts/lab-start.sh --dry-run

# laptop (WSL), MUTATING, costs money: asks for "yes"
scripts/lab-start.sh
```
The gateway starts first and must pass before any other VM starts (ADR-035). For each VM the script checks: agent *Ready*,
SSH answers, `eth1` unmanaged and without an IP (ADR-034).

**Expected** (`gw-01`, 88 seconds):
```
OK    gw-01: agent Ready, SSH works, eth1 unmanaged and without IP
```

## Stop
Every session that starts a VM ends with this, also after a short test.
```bash
# laptop (WSL), read-only: is anyone logged in?
ssh gw-01 who

# laptop (WSL), read-only: what would be deallocated?
scripts/lab-stop.sh --dry-run

# laptop (WSL), MUTATING: asks for "yes"; the gateway goes last and ends SSH and DNS access
scripts/lab-stop.sh
```
**Expected** (`gw-01`, 46 seconds):
```
Final state:
  gw-01: VM deallocated
OK    0 lab VMs left running
```

## Verification
- `scripts/lab-status.sh` ends with `OK    every lab VM is deallocated and tagged`.
- Only `VM deallocated` stops compute billing. `VM stopped` still bills.
- Deallocated VMs still count toward the vCPU quota (ISS-004).

## If you forget: Auto-shutdown
- `gw-01` deallocates at **01:00 UTC+4**; an email comes 30 minutes before (it fired on 2026-11-25: ISS-017). Every new lab
  VM needs its own schedule (ADR-027).
- It is a safety net: forgetting still costs the hours until 01:00.
- Working past 01:00? The email has *Postpone: 1 hour*, *Postpone: 2 hours* and *Skip this instance* links (not tried yet).

## Troubleshooting
| Symptom | Look at |
|---|---|
| `FAIL … VM agent not Ready` | ISS-016; [`serial-console-rescue`](../../notes/azure/serial-console-rescue.md) |
| `FAIL … no SSH` | Is Tailscale connected on the laptop? Does the `~/.ssh/config` entry exist? |
| `FAIL … ADR-034 check` | ADR-034 (`60-net.rules` mask), [`accelerated-networking-mana`](../../notes/azure/accelerated-networking-mana.md) |
| `ERROR: the gateway is not running` | `scripts/lab-start.sh --role gateway` first |
| `ERROR: not every VM is deallocated` | The gateway was left on so you keep access; `scripts/lab-status.sh`, then run the stop again |
| Who or what stopped a VM? | Activity log: `claims.idtyp` is `user` (a person) or `app` (a service or schedule) |

Only the successful runs have been seen. The failure rows come from reading the scripts and from ISS-016.

## Rollback
- Started by mistake: run the stop. Stopped by mistake: run the start. Disks, the static IP and Tailscale keep their state.

## Related
- ADR-027 (stop and Auto-shutdown), ADR-034 (`eth1`), ADR-035 (start checks) · ISS-004, ISS-014, ISS-016, ISS-017
- [`scripts/README.md`](../../scripts/README.md), [`cost-and-budgets`](../../notes/azure/cost-and-budgets.md)
- TODO (phase 4): indexer cluster maintenance mode before peers stop. TODO (phase 5): the SHC order.
