# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-24 (session 08)

## Where we are
- **Phase 1: Azure foundations**, nearly done.
  - Done: budget, RG, VNet + subnets, NSGs, Private DNS zone + link, tailnet policy, `gw-01` (ISS-016, ADR-034),
    Tailscale subnet router, SSH, `dnf update`, all resources tagged, lab scripts written, **build log re-checked,
    Phase 1 diagram, VNet and subnet router notes drafted**.
  - Left: the Auto-shutdown trigger (ISS-017, **01:00 on 2026-11-25**), first real `lab-start`/`lab-stop` runs, Samir's
    review of the notes and diagrams.
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–7 done; planned: 8 NAT gateway)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: RUNNING on purpose** (at 22:00 UTC+4, 2026-11-24) so that the 01:00 Auto-shutdown is the test.
    - D2s_v6, `resf` 9-base 9.9.20261112, kernel 5.14.0-741.24.1, static 10.10.5.10, Trusted launch, boot diagnostics on.
    - Guest: `60-net.rules` masked (ADR-034), Tailscale with auto-update on, forwarding on, firewalld inactive. NIC IP
      forwarding off (SNAT on, ADR-028).
    - **Auto-shutdown 01:00 UTC+4** with an email 30 min before (never seen to fire: ISS-017).
    - With it: NIC `gw-01297`, OS disk (Standard SSD, 10 GB), `pip-gw-01`, schedule `shutdown-computevm-gw-01`.
  - Budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson).
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` (Windows app, behind a hard NAT). `gw-01` is `tag:subnet-router`, key expiry disabled, both routes
    auto-approved, rejoins by itself after a deallocate/start, direct connection (needs UDP 41641 in, ADR-024).
- vCPU usage: **2 of 33**. Running VMs: `gw-01`.

## Done recently (2026-11-24, session 08)
- Build log re-check with read-only `az`: what was compared matches (not re-checked: entries 1–2, part of entry 6).
- Phase 1 diagram in `network.md`; laptop arrow in `topology.md`; stale lines fixed.
- Effective routes of `gw-01`: Azure splits `100.64.0.0/10` into 113 *None* routes (the docs list one). A /10 UDR for
  SNAT-off may lose to them: test in Phase 3.
- New Draft notes: `azure/vnet-subnets`, `linux/tailscale-subnet-router`.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only.
1. `scripts/lab-status.sh`: the Auto-shutdown result.
   - `VM deallocated`: ADR-027 passes, close ISS-017. First ask whether anyone stopped it by hand, and whether the 00:30
     email came.
   - `VM stopped` or `VM running`: note it, `scripts/lab-stop.sh`, then choose another safety net (ADR-027).
2. First real `scripts/lab-start.sh` (OK needed; needs `gw-01` deallocated).
3. In `/var/log/messages` on `gw-01`: graceful or hard power-off at 01:00?
4. First real `scripts/lab-stop.sh` at the end (OK needed): Phase 1's "leaves 0 running VMs".
5. Samir: preview both diagrams (not seen rendered yet), review the Draft notes (9) and the scaffold before the repo
   goes public.
6. Phase 1 leftovers: runbooks `lab-start-stop.md` and `add-a-vm.md` (`docs/runbooks/README.md`), `curl ifconfig.me` on
   `gw-01` (`outbound-and-private-subnets`), ADR-023's SKU line still says phase 1.
7. Phase 2 planning (docs only, can start any time): the three Phase 2 rows under Open decisions, then the Splunk 10.6
   system requirements and Linux install pages. **No Phase 2 build before the Auto-shutdown result is known.**
8. Later:
   - Tailscale: repo policy file vs console; why `gw-01`'s SSH replies pass without a grant from the tag (skipped)
   - install `shellcheck`? The scripts were not linted
   - Phase 2: an `~/.ssh/config` entry for each Splunk VM (ADR-035)
   - TODO (phase 6): `PermitRootLogin no` in one SSH baseline for every node

## Blockers
- None. Watch the cost: `gw-01` bills until 01:00, or until someone deallocates it.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| Replacement for Auto-shutdown, if the 01:00 run fails | Phase 1 | ADR-027 names "Scheduled actions for VMs" (not verified) |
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
| Regional vCPUs used | 2 / 33 (`gw-01`, running) |
| Dsv6 / Dsv7 family | 2 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | OS disk ~$1.20/month, `pip-gw-01` $3.65/month, DNS zone ~$0.50/month; `gw-01` compute $0.121/h only while running |
| Today | Session 06 ≈ 6.5 h (≈ $0.80); sessions 07–08 from 18:39, ≈ $0.77 if it ends at 01:00 (≈ $2.90/day if it doesn't) |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: fixed ≈ $5.35/month + $0.121/h while `gw-01` runs. Phase 2+: + NAT gateway ~$36.50/month |
