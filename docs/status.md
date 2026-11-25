# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-26 (session 09)

## Where we are
- **Phases 0 and 1 done. Next: Phase 2, standalone Splunk** (not started; planning is docs only).
  - Phase 1: every box ticked, every "done when" criterion holds, all 9 notes reviewed by Samir (2026-11-26). The preview
    of the 2 diagrams and the scaffold moved to Phase 6 (due before the repo goes public).
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–7 done; planned: 8 NAT gateway)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: deallocated** (2026-11-26 00:52 UTC+4, by `lab-stop.sh`).
    - D2s_v6, `resf` 9-base 9.9.20261112, kernel 5.14.0-741.24.1, static 10.10.5.10, Trusted launch, boot diagnostics on.
    - Guest: `60-net.rules` masked (ADR-034), Tailscale with auto-update on, forwarding on, firewalld inactive. NIC IP
      forwarding off (SNAT on, ADR-028).
    - **Auto-shutdown 01:00 UTC+4** with an email 30 min before: works (deallocates, graceful; ISS-017).
    - With it: NIC `gw-01297`, OS disk (Standard SSD, 10 GB), `pip-gw-01`, schedule `shutdown-computevm-gw-01`.
  - Budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson).
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` (Windows app, behind a hard NAT). `gw-01` is `tag:subnet-router`, key expiry disabled, both routes
    auto-approved, rejoins by itself after a deallocate/start, direct connection (needs UDP 41641 in, ADR-024).
- vCPU usage: **2 of 33**. Running VMs: none.

## Done recently (2026-11-25/26, session 09)
- Auto-shutdown fired on 2026-11-25: email 00:31, deallocated 01:02 by an app identity, graceful guest shutdown.
- First real `lab-start.sh` (88 s, all checks passed) and `lab-stop.sh` (46 s, 0 VMs left); runbook
  `docs/runbooks/lab-start-stop.md`. `gw-01` goes out through `pip-gw-01` (confirmed).
- No `TODO (phase 1)` left: outdated ones closed, the rest moved to phase 2.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only.
1. Phase 2 planning (docs only): the Phase 2 rows under Open decisions, then the Splunk 10.6 system requirements and
   Linux install pages.
2. Phase 2 build (each step needs an OK): NAT gateway (~$36.50/month from creation) just before the first Splunk VM.
   Write the runbook `add-a-vm.md` while building that VM.
3. Any session that starts a VM ends with `scripts/lab-stop.sh` in the same run
   ([runbook](runbooks/lab-start-stop.md)).
4. Samir: preview both diagrams (not seen rendered yet) and the scaffold before the repo goes public (Phase 6 checkbox).
5. Later:
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command` (planned in `notes/README.md`, never
     written); re-check of build log entries 1–2 and the image, disk and security settings in entry 6
   - ISS-002: find the az CLI way to list inherited policy assignments (optional)
   - Tailscale: repo policy file vs console; why `gw-01`'s SSH replies pass without a grant from the tag (skipped)
   - install `shellcheck`? The scripts were not linted
   - Phase 2: an `~/.ssh/config` entry for each Splunk VM (ADR-035)
   - Phase 2: how long Azure waits for the guest before it cuts the power, vs splunkd's stop timeout (ISS-017)
   - TODO (phase 6): `PermitRootLogin no` in one SSH baseline for every node

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| How to apply the ADR-034 mask at VM creation (cloud-init custom data vs first-boot Run Command) | Phase 2 (first Splunk VM) | ADR-034 TODO |
| NAT gateway SKU (Standard vs StandardV2) | Phase 2 | Same price; verify regional support (ADR-023) |
| Standalone VM: throwaway `splk-sa-01` vs reuse | Phase 2 | Recommendation: throwaway |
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
| Regional vCPUs used | 2 / 33 (`gw-01`, deallocated) |
| Dsv6 / Dsv7 family | 2 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | OS disk ~$1.20/month, `pip-gw-01` $3.65/month, DNS zone ~$0.50/month; `gw-01` compute $0.121/h only while running |
| `gw-01` compute | 2026-11-24 18:39 → 01:02: ≈ $0.77. 2026-11-25 11:44 → 00:52: ≈ $1.59 (left running ~13 h between test steps) |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: fixed ≈ $5.35/month + $0.121/h while `gw-01` runs. Phase 2+: + NAT gateway ~$36.50/month |
