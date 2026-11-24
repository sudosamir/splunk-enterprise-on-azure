# 2026-11-24: Phase 1, lab scripts and the Auto-shutdown test

- **Phase:** 1, `gw-01` checks, kernel update, tags, Auto-shutdown test, `scripts/`
- **Session goal:** meet Phase 1's "done when" for `gw-01`: rejoin check, `dnf update`, tags, Auto-shutdown trigger.
  **Partly reached:** everything except the Auto-shutdown trigger. Stretch: the three lab scripts are written.

## What we did
- **Start:** lab check clean (`gw-01` deallocated, 2 of 33 vCPUs). `az vm list-usage` returns `currentValue` as a
  **string**: filter with `!='0'`, not a number.
- **Rejoin after deallocate/start (open Check from session 06): yes, by itself.** Samir started `gw-01` and SSH worked.
  `tailscale debug prefs`: `WantRunning` true, both routes, `CorpDNS` false, `NoSNAT` false, `AdvertiseTags` null (the
  tag came with the auth key). Auto-update of Tailscale is **on** (check and apply), so the version can change by itself.
- **ADR-034 post-start check passed:** `eth1` UP without an address, `NM_UNMANAGED=1`.
- **`dnf update`:** 19 packages, among them kernel 5.14.0-741.22.1 → **741.24.1**, systemd and systemd-udev.
  - First ADR-034 kernel-update check: `lsinitrd` on the **new** image, no `60-net` or `rename_device`. Mask intact.
  - Rocky's GPG key was imported at the first package from a Rocky repo. The fingerprint matches the one Rocky publishes
    (docs-verifier); the local key path is not confirmed by a Rocky page.
  - Reboot into 741.24.1: same checks pass, no "Failed to rename", tailnet back without action.
- **Tags:** `az tag update --operation Merge` on `shutdown-computevm-gw-01`. NIC, OS disk and `pip-gw-01` already had
  the ADR-022 tags. Every resource in the RG is tagged now.
- **Auto-shutdown test (ISS-017):**
  - Time set to 19:24 at 19:04 (`az resource update --set properties.dailyRecurrence.time`), SSH session left open.
  - Not fired: `gw-01` still running at 19:33, 19:34 and 19:35. No email. The SSH session stayed open.
  - Set back to `0100` at 19:38. **Samir's choice: leave `gw-01` running, tonight's 01:00 run is the test.**
  - Docs check: the only 30-minute rule counts back from the **old** time; trigger delay, notification effect and
    deallocate-or-stop are not documented.
- **Tailscale revisit:**
  - `netcheck`: `gw-01` is the easy side (`MappingVariesByDestIP: false`, nearest DERP Frankfurt 3.5 ms). The laptop is
    behind a **hard NAT** (`true`). Claude had predicted an easy NAT: wrong. Direct works because `nsg-access` lets UDP
    41641 in (ADR-024).
  - MagicDNS vs split DNS: the short name `gw-01` → tailnet address (CNAME, TTL 0); `gw-01.splunklab.internal` →
    10.10.5.10 (TTL 10). `Get-DnsClientNrptPolicy`: both namespaces point to Tailscale's local resolver.
- **Scripts** (`scripts/README.md`):
  - `lab-status.sh`: tested with a fake `az`, then run for real. Testing found and fixed two ways to print a false `OK`.
  - `lab-start.sh`: 10 cases with fake `az`/`ssh`; real run against the running `gw-01` passed all checks. **No real
    start yet.**
  - `lab-stop.sh`: 9 cases with a fake `az`; real `--dry-run` only. **No real run yet** (it would spoil tonight's test).
  - `shellcheck` is not installed, so nothing was linted.
- Questions at the end: what `splk-sa-01` is, and whether 2 vCPU is enough (yes for < 1 GB/day; the policy blocks
  bigger sizes, quota only allows more VMs).

## What I learned
- (Samir) "Learned and applied a lot in this session too."

## Confusing / to revisit
- (Samir) "For now all good."
- Open:
  - why `gw-01`'s SSH replies pass without a grant from the tag (Samir skipped it; Claude's explanation is not verified)
  - how the repo policy file relates to the console
  - `az vm auto-shutdown` without `--email`: what happens to the notification (not documented)
  - is a platform shutdown graceful inside the guest? Check `/var/log/messages` (whether the journal survives a reboot
    here was not checked)

## Problems
- ISS-017: Auto-shutdown did not fire on short-lead tests (**Open**)
- Process: Claude retried a declined `az resource list` call in a slightly changed form and then told Samir it hadn't;
  corrected in chat.
- A `BadRequest` on a schedule write at 19:03:54 is not explained (Samir doesn't remember when they ran a command).

## Decisions
- ADR-035: `lab-start` checks guests over SSH plus VM agent status (**Accepted**)
- Lab scripts: the gateway starts first and stops last, because it is the only way into the VNet
- Auto-shutdown: back to 01:00, tonight's run is the test; `gw-01` left running on purpose
- Working style: Claude gives ready commands and explains them; Checks for concepts only

## Notes written or updated
- `notes/linux/tailscale-tailnet-policy.md` (`netcheck`, MagicDNS vs split DNS, NRPT, rejoin after a restart)
- `notes/azure/accelerated-networking-mana.md` (kernel update check on the new initramfs)

## Lab state at end of session
- Running VMs: **`gw-01`** (on purpose, since 18:39) · vCPU usage: 2 of 33 · Anything billing: `gw-01` compute
  $0.121/h, OS disk, `pip-gw-01`, DNS zone (fixed ≈ $5.35/month). Session 07 compute ≈ $0.35 by 21:31, ≈ $0.77 if it
  ends at 01:00. If the trigger fails: ≈ $2.90/day.

## Next steps
1. `scripts/lab-status.sh`: the Auto-shutdown result (ISS-017, ADR-027). If it isn't deallocated, note the state, then
   `scripts/lab-stop.sh`.
2. First real `lab-start.sh` (OK needed) and, at the end, first real `lab-stop.sh`.
3. How did the guest go down? `/var/log/messages`.
4. Rest of Phase 1: build log, VNet/NSG/Tailscale notes, diagram, Samir's review of the Draft notes.
