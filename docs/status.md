# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-26 (session 10)

## Where we are
- **Phase 2, standalone Splunk: planning done, build not started.** Phases 0 and 1 are done.
  - Phase 2 decisions: ADR-036 (throwaway `splk-sa-01`), ADR-037 (NAT gateway StandardV2), ADR-038 (ADR-034 mask
    via cloud-init `bootcmd` in custom data), ADR-039 (data disk at `/opt/splunk`). Budget goes to €100.
  - The build plan is in the build log's Planned order, items 8–10.
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–7 done; planned: 8 NAT
  gateway, 9 `splk-sa-01`, 10 its first boot)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables, no NAT gateway yet)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: deallocated** (since 2026-11-26 00:52 UTC+4; not started in session 10).
    - D2s_v6, `resf` 9-base 9.9.20261112, kernel 5.14.0-741.24.1, static 10.10.5.10, Trusted launch, boot diagnostics on.
    - Guest: `60-net.rules` masked (ADR-034), Tailscale with auto-update on, forwarding on, firewalld inactive. NIC IP
      forwarding off (SNAT on, ADR-028).
    - **Auto-shutdown 01:00 UTC+4** with an email 30 min before: works (deallocates, graceful; ISS-017).
    - With it: NIC `gw-01297`, OS disk (Standard SSD, 10 GB), `pip-gw-01`, schedule `shutdown-computevm-gw-01`.
  - Budget `budget-splunklab-monthly` (still €50); `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson).
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` (Windows app, behind a hard NAT). `gw-01` is `tag:subnet-router`, key expiry disabled, both routes
    auto-approved, rejoins by itself after a deallocate/start, direct connection (needs UDP 41641 in, ADR-024).
- vCPU usage: **2 of 33** (checked 2026-11-26). Running VMs: none.

## Done recently (2026-11-26, session 10)
- Read the Splunk 10.6 system requirements, install and systemd pages, plus the Azure NAT Gateway, custom data,
  cloud-init and disk pages (three docs-verifier runs).
- Decided ADR-036 to ADR-039 and the budget (€100). Closed the TODOs these settle in ADR-022/023/034, `network.md`,
  `sizing.md` and the roadmap.
- New: [`infra/azure/cloud-init/rocky9-baseline.yaml`](../infra/azure/cloud-init/rocky9-baseline.yaml); Phase 2 costs in
  `sizing.md` (≈ $48/month fixed); ISS-018 (`list-usage` values are strings).

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only.
1. Before the build (Claude, docs only): host caching recommendation and E6 IOPS/throughput limits for the data disk
   (ADR-039 TODOs).
2. Phase 2 build (each step needs Samir's OK, cost stated), build log items 8–10:
   - raise the budget to €100 (free)
   - create the NAT gateway StandardV2 + IP (≈ $36.50/month from creation; stop if the V2 IP price looks off)
   - create `splk-sa-01` ($0.121/h running; disks ≈ $6/month)
   - first-boot checks **before any reboot**, then the static IP 10.10.3.21 (= second-boot test of the mask)
   - write the runbook `add-a-vm.md` while doing it, and end with `scripts/lab-stop.sh`
3. Then: data disk mount, OS prep (user, THP, ulimits, chrony, firewalld) and the Splunk 10.6 install. Write the runbook
   `splunk-install-rocky.md` while doing it.
4. Any session that starts a VM ends with `scripts/lab-stop.sh` in the same run
   ([runbook](runbooks/lab-start-stop.md)).
5. Samir: preview both diagrams (not seen rendered yet) and the scaffold before the repo goes public (Phase 6 checkbox).
6. Later:
   - Notes after the build: cloud-init custom data, NAT gateway SKUs, Splunk disk layout and `minFreeSpace`
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command` (planned in `notes/README.md`, never
     written); re-check of build log entries 1–2 and the image, disk and security settings in entry 6
   - ISS-002: find the az CLI way to list inherited policy assignments (optional)
   - Tailscale: repo policy file vs console; why `gw-01`'s SSH replies pass without a grant from the tag (skipped)
   - install `shellcheck`? The scripts were not linted
   - Phase 2: an `~/.ssh/config` entry for each Splunk VM (ADR-035); `nsg-search` rules as needed (8000 first, ADR-036)
   - Phase 2: how long Azure waits for the guest before it cuts the power, vs splunkd's stop timeout (ISS-017)
   - Phase 2: verify that an Azure VM can't be renamed (ADR-036, URL to verify)
   - TODO (phase 6): `PermitRootLogin no` in one SSH baseline for every node

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| How to disable THP (tuned profile vs systemd unit vs kernel argument) | Phase 2 (OS prep) | Splunk 10.6 says turn THP off but gives no method |
| `RequiresMountsFor=/opt/splunk` drop-in for `Splunkd.service` | Phase 2 (OS prep) | ADR-039 TODO |
| Dsv6/Dsv7 family quota increase (e.g. 10 → 16 each) | Phase 3 | ADR-026: without it Phase 5 fills both families exactly. Free; admin OK first |
| `splk-mgmt-01/02`, `splk-hf-01`: D2s_v6 vs D2s_v7 | Phase 3 | ADR-026; depends on the quota request |
| Tailscale SNAT revisit (syslog source IPs) | Phase 3 | ADR-028 keeps SNAT on for now; SNAT off needs the /10 UDR test first (`network.md`) |
| HEC location (HF vs indexers) | Phase 3 | |
| Syslog approach on HF (SC4S vs rsyslog/syslog-ng → files → UF/HF) | Phase 3 | |
| RF/SF | Phase 4 | Default RF=3/SF=2 |
| SHC replication port | Phase 5 | |

## Quota & cost snapshot
| Item | Value |
|---|---|
| Regional vCPUs used | 2 / 33 (`gw-01`, deallocated). Phase 2 with `splk-sa-01`: 4 / 33 |
| Dsv6 / Dsv7 family | 2 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | OS disk ~$1.20/month, `pip-gw-01` $3.65/month, DNS zone ~$0.50/month; `gw-01` compute $0.121/h only while running |
| `gw-01` compute | Session 10: none (not started) |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: €50/month, to be raised to **€100** before the NAT gateway; expires 2028-10-31 |
| Expected cost | Now: fixed ≈ $5.35/month. Phase 2: fixed ≈ $48/month (+ NAT gateway, IP, `splk-sa-01` disks) + ≈ $0.24/h while both VMs run |
