# 2026-11-26: Phase 2 build: NAT gateway StandardV2, `splk-sa-01`, data disk at /opt/splunk

- **Phase:** 2, standalone build (build log items 8–10, then the data disk)
- **Session goal:** `splk-sa-01` up and healthy: budget, NAT gateway, VM with custom data, first-boot checks, static IP
  (second-boot test), `lab-stop.sh`. **Reached**, plus the data disk mount (Samir chose to continue).

## What we did
- **Lab check** (read-only): matched status (2 of 33 vCPUs, `gw-01` deallocated).
- **Docs** (two docs-verifier runs, all pages in the reading list):
  - E6 = 500 IOPS / 100 MB/s, burst 600 / 150. D2s_v6 = 3,750 IOPS uncached, so the disk is the limit.
  - Microsoft's caching guidance: "None for write-heavy". The docs disagree on the portal default.
  - NAT gateway StandardV2 is **GA** (Azure Update 547772, "Launched"). Same price as Standard. The V2 IP price is still
    unpublished.
- **Budget** €50 → €100 (build log entry 1 update).
- **NAT gateway** (entry 8):
  - Built the V2 public IP first, then `ng-splunklab-gwc` on the 4 Splunk subnets (not `snet-access`).
  - Samir decided to proceed without a published V2 IP price, and check Cost analysis in 24–48 h.
  - Samir asked whether `pip-gw-01` could provide the outbound access instead. We walked through ADR-023 option B
    (`gw-01` as NAT) against the coming phases; NAT gateway (C) stays.
- **`splk-sa-01`** (entry 9):
  - Host caching **None** decided (Samir), closing the ADR-039 TODO.
  - The portal's preview wizard defaulted to Premium on both disks and Read/Write caching, left "delete with VM"
    unticked for the NIC and the data disk, pre-filled the tenant email for auto-shutdown, and once reset vTPM to off.
    All were caught on screenshots.
  - Attempts 1–2: "Unable to validate", Create greyed out. Samir isolated it by removing the custom data; Claude
    found three `›` characters in the file. An ASCII-only file validated (**ISS-019**).
  - Auto-shutdown set after Create; the schedule was tagged with `az tag update` (Samir ran it).
- **First boot / static IP / second boot** (entry 10):
  - Mask present with `udev_rules_t`; `bootcmd` ran (frequency always); cloud-init 24.4.
  - Root has no LVM; no temp disk; `/dev/disk/azure/data/by-lun/0` → `nvme0n2`.
  - Outbound through the NAT gateway works (`HTTP/2 200`).
  - Static 10.10.3.21: Azure restarted the VM, and boot 2 passed (`eth1` unmanaged, no IP). DNS followed the new IP.
- **Data disk:** GPT + XFS on LUN 0, fstab by UUID with `nofail`, `mount -a`, `restorecon` (`unlabeled_t` → `usr_t`).
  The reboot test (boot 3) passed.
- **`lab-stop.sh`:** both VMs deallocated, "OK 0 lab VMs left running".
- **Permissions:** found `Bash(az disk *)` and one-off rules written into the committed settings by "always allow"
  clicks. Narrowed to `az disk list/show` (Samir's decision) (**ISS-020**).

## What I learned
- (Samir) Creating an external storage device (data disk) and the advanced VM settings. The commands for attaching new
  storage: known from RHCSA but forgotten, so a nice refresher.

## Confusing / to revisit
- (Samir) All clear.
- Open (Claude):
  - Does private DNS autoregistration drop a deallocated VM's record? Observed, not verified in the docs.
  - Is boot-diagnostics managed storage billed? The wizard says "nominal charge", the docs say not billed.
- **Check** (can the internet SSH in through the NAT gateway's IP?): skipped. Answer: no. A NAT gateway only
  translates connections the VM opens; unsolicited inbound has nothing to map to.

## Problems
- ISS-019: Create-VM wizard "Unable to validate", Create greyed out: non-ASCII characters in custom data (resolved)
- ISS-020: "Always allow" clicks rewrote the committed `.claude/settings.json` (workaround)

## Decisions
- No new ADR.
  - Host caching **None** is recorded in ADR-039, closing its TODO.
  - Proceeding with StandardV2 without a published IP price falls under ADR-037 (build log entry 8).
  - ADR-023 (NAT gateway) was re-affirmed after Samir's question.
  - The `az disk` permissions narrowing follows the ADR-031 pattern (ISS-020).

## Notes written or updated
- New (Draft): `notes/azure/nat-gateway.md`, `notes/azure/cloud-init-custom-data.md`, `notes/azure/data-disks.md`.
- Runbooks: `docs/runbooks/add-a-vm.md` (draft), `docs/runbooks/splunk-install-rocky.md` (section 1);
  `lab-start-stop.md` last-run line.
- Reading list: 9 pages added, 15 updated.
- Screenshots: 19 in `screenshots/2026-11-26-11-phase2-nat-gateway-splk-sa-01-build/` (gitignored). Some show the
  tenant account, the organization name or an email address: crop them before any guide use.

## Lab state at end of session
- Running VMs: none (`gw-01`, `splk-sa-01` deallocated) · vCPU usage: 4 of 33 · Anything billing: NAT gateway + 2 public
  IPs, 3 disks, DNS zone (fixed ≈ $48/month)

## Next steps
1. Samir reviews the drafts (3 notes, 2 runbooks).
2. OS prep on `splk-sa-01`, docs first: THP and `RequiresMountsFor` decisions, `splunk` user + ownership, ulimits, chrony,
   firewalld.
3. Splunk 10.6 install. On or after 2026-11-28: read the V2 IP charge in Cost analysis. Clean up `settings.local.json`.
