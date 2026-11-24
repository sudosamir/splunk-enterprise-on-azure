# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-24 (session 07)

## Where we are
- **Phase 1: Azure foundations**, nearly done.
  - Done: budget, RG, VNet + subnets, NSGs, Private DNS zone + link, tailnet policy, `gw-01` (ISS-016, ADR-034),
    Tailscale subnet router, SSH, **`dnf update` with a new kernel**, **all resources tagged**, **lab scripts written**.
  - Left: the Auto-shutdown trigger (ISS-017, **tonight 01:00**), first real `lab-start`/`lab-stop` runs, build log and
    notes.
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–7 done; planned: 8 NAT gateway)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: RUNNING on purpose** (at 21:31 UTC+4, 2026-11-24) so that the 01:00 Auto-shutdown is the test.
    - D2s_v6, `resf` 9-base 9.9.20261112, kernel 5.14.0-741.24.1, static 10.10.5.10, Trusted launch, boot diagnostics on.
    - Guest: `60-net.rules` masked (ADR-034), Tailscale with auto-update on, forwarding on, firewalld inactive.
    - **Auto-shutdown 01:00 UTC+4** with an email 30 min before (never seen to fire: ISS-017).
    - With it: NIC `gw-01297`, OS disk (Standard SSD, 10 GB), `pip-gw-01`, schedule `shutdown-computevm-gw-01`.
  - Budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson).
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` (Windows app, behind a hard NAT). `gw-01` is `tag:subnet-router`, key expiry disabled, both routes
    auto-approved, rejoins by itself after a deallocate/start, direct connection (needs UDP 41641 in, ADR-024).
- vCPU usage: **2 of 33**. Running VMs: `gw-01`.

## Done recently (2026-11-24, session 07)
- `gw-01` rejoins the tailnet by itself; ADR-034 check passed after a start and after the kernel update.
- `dnf update` (kernel 741.24.1); new initramfs clean (`lsinitrd`), mask survived the `systemd-udev` upgrade.
- Schedule resource tagged; the NIC, OS disk and `pip-gw-01` were already tagged.
- Auto-shutdown test with a 20-minute lead: **did not fire**; cause unknown (ISS-017). Back to 01:00.
- Tailscale revisit: `netcheck` (hard NAT vs easy side), MagicDNS vs split DNS, NRPT.
- Scripts: `lab-status.sh` (done), `lab-start.sh` (checks run on `gw-01`, no real start yet), `lab-stop.sh` (dry run
  only). **ADR-035:** `lab-start` checks by SSH plus agent status.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only.
1. `scripts/lab-status.sh`: the Auto-shutdown result.
   - `VM deallocated`: ADR-027 passes, close ISS-017. First ask whether anyone stopped it by hand.
   - `VM stopped` or `VM running`: note it, `scripts/lab-stop.sh`, then choose another safety net (ADR-027).
2. First real `scripts/lab-start.sh` (OK needed; needs `gw-01` deallocated).
3. In `/var/log/messages` on `gw-01`: graceful or hard power-off at 01:00?
4. First real `scripts/lab-stop.sh` at the end (OK needed): Phase 1's "leaves 0 running VMs".
5. Rest of Phase 1: build log check, VNet/NSG/Tailscale notes, Phase 1 network diagram in `network.md` (reuse session
   06's Mermaid), the laptop arrow in `topology.md`.
6. Samir: review the Draft notes (7) and the scaffold before the repo goes public.
7. Later:
   - Tailscale: repo policy file vs console; why `gw-01`'s SSH replies pass without a grant from the tag (skipped)
   - install `shellcheck`? The scripts were not linted
   - Phase 2: an `~/.ssh/config` entry for each Splunk VM (ADR-035)
   - TODO (phase 6): `PermitRootLogin no` in one SSH baseline for every node

## Blockers
- None. Watch the cost: `gw-01` bills until 01:00, or until someone deallocates it.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| Replacement for Auto-shutdown, if tonight's run fails | Phase 1 | ADR-027 names "Scheduled actions for VMs" (not verified) |
| How to apply the ADR-034 mask at VM creation (cloud-init custom data vs first-boot Run Command) | Phase 2 (first Splunk VM) | ADR-034 TODO |
| Dsv6/Dsv7 family quota increase (e.g. 10 → 16 each) | Phase 3 | ADR-026: without it Phase 5 fills both families exactly. Free; admin OK first |
| `splk-mgmt-01/02`, `splk-hf-01`: D2s_v6 vs D2s_v7 | Phase 3 | ADR-026; depends on the quota request |
| Tailscale SNAT revisit (syslog source IPs) | Phase 3 | ADR-028 keeps SNAT on for now |
| NAT gateway SKU (Standard vs StandardV2) | Phase 2 | Same price; verify regional support (ADR-023) |
| Standalone VM: throwaway `splk-sa-01` vs reuse | Phase 2 | Recommendation: throwaway |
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
| Today | Session 06 ≈ 6.5 h (≈ $0.80); session 07 from 18:39, ≈ $0.77 if it ends at 01:00 (≈ $2.90/day if it doesn't) |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: fixed ≈ $5.35/month + $0.121/h while `gw-01` runs. Phase 2+: + NAT gateway ~$36.50/month |
