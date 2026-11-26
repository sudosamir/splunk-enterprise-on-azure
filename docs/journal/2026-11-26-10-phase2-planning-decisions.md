# 2026-11-26: Phase 2 planning: standalone, NAT gateway SKU, mask at creation, disk layout

- **Phase:** 2, planning (docs only, no Azure changes)
- **Session goal:** settle the Phase 2 open decisions as ADRs and write a `splk-sa-01` build plan ready to run.
  **Reached.**

## What we did
- **Read-only lab check:** subscription "Samir"; `gw-01` deallocated; 2 of 33 regional vCPUs (Dsv6 2 of 10). It
  matched status.md. ISS-018 came up while writing the usage query.
- **Official docs**, three docs-verifier runs (all pages are in the reading list):
  - **Splunk 10.6:**
    - Rocky Linux 9 x86_64 and XFS supported.
    - Since 10.2, Splunk doesn't run as root by default, and the docs say it doesn't create the `splunk` user.
    - `enable boot-start -systemd-managed 1` is required (the default is still init.d).
    - ulimits: 64000 open files, 16000 processes.
    - THP: "turn off", but no method is given.
    - Index storage on a volume separate from the OS. `minFreeSpace` (5000 MiB) watches the index partitions and
      the dispatch dir; below it, indexing pauses.
  - **NAT Gateway:**
    - StandardV2 is supported in Germany West Central, and Microsoft recommends it.
    - It needs a StandardV2 public IP, whose price isn't in the Retail Prices API yet.
    - No in-place upgrade from Standard.
  - **Custom data and cloud-init:**
    - Custom data is processed at first boot only, can't be changed after creation, and must hold no secrets.
    - `bootcmd` runs early on every boot. `runcmd` runs once, late in boot 1.
    - Run Command needs the VM agent and outbound 443.
    - Root-disk growth on RHEL-family images is manual.
- **Decisions** (Samir picked the recommended option on all four): ADR-036 to ADR-039. Budget: €100 (Samir chose it
  over the recommended €75).
- **Docs:**
  - TODOs closed in ADR-022, ADR-023, ADR-034, `network.md` (`splk-sa-01` row, NAT SKU), `sizing.md` (Phase 2
    costs: ≈ $48/month fixed) and the roadmap.
  - New `infra/azure/cloud-init/rocky9-baseline.yaml`.
  - Build plan: build log Planned order, items 8–10.
  - Status: three open decisions removed, two added (THP method, `RequiresMountsFor`).
- **Check** (bootcmd and boot 2): skipped by Samir. The answer is in the session: the link is created early in boot
  1, which is healthy, so it's on disk before udev runs on boot 2.

## What I learned
- (Samir) All clear; no specifics given.

## Confusing / to revisit
- (Samir) Nothing.
- Open (Claude):
  - The StandardV2 public IP price. Read it in the portal before Create.
  - Whether StandardV2 is formally GA. No official page says so outright.
  - The RESF image's root layout (LVM or not) and whether azure-vm-utils is installed. Both get recorded at the
    `splk-sa-01` first boot.

## Problems
- ISS-018: `az vm list-usage` `currentValue` is a string, so a numeric `--query` filter fails (resolved).

## Decisions
- ADR-036: Standalone Splunk: throwaway `splk-sa-01` in `snet-search` (10.10.3.21)
- ADR-037: NAT gateway SKU: StandardV2
- ADR-038: Applying the ADR-034 mask at VM creation: cloud-init `bootcmd` in custom data
- ADR-039: Splunk VM disk layout: one data disk mounted at `/opt/splunk`
- Budget `budget-splunklab-monthly` to €100 before the NAT gateway (build log item 8; no ADR: it's a setting)

## Notes written or updated
- None (planning only). Planned after the build: cloud-init custom data, NAT gateway SKUs, Splunk disk layout and
  `minFreeSpace`.
- Reading list: about 40 pages added or re-checked (Splunk 10.6 install/system requirements, NAT gateway, custom data,
  cloud-init, disks).
- Screenshots: none this session.

## Lab state at end of session
- Running VMs: none (`gw-01` deallocated, not started this session) · vCPU usage: 2 of 33 · Anything billing: OS
  disk, `pip-gw-01`, DNS zone (fixed ≈ $5.35/month)

## Next steps
1. Claude, before the build: host caching recommendation and E6 IOPS limits for the data disk.
2. Build (each step needs Samir's OK): budget → €100, NAT gateway StandardV2, `splk-sa-01`, first-boot checks, static
   IP. Runbook `add-a-vm.md`. End with `lab-stop.sh`.
3. Then the data disk mount, OS prep and the Splunk 10.6 install (runbook `splunk-install-rocky.md`).
