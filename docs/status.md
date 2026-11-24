# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-24 (session 06)

## Where we are
- **Phase 1: Azure foundations**, nearly done.
  - Done: budget, RG, VNet + subnets, NSGs, Private DNS zone + link, tailnet policy, **`gw-01` repaired (ISS-016
    Resolved, ADR-034)**, **Tailscale subnet router live**, split DNS and SSH tested from the laptop.
  - Left: verify the Auto-shutdown trigger, `scripts/` start/stop/status, the Tailscale hands-on revisit.
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–7 done; planned: 8 NAT gateway)

## Lab state
- Azure (`rg-splunklab-gwc`):
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: deallocated (verified).**
    - D2s_v6, `resf` 9-base 9.9.20261112, static 10.10.5.10, Trusted launch, boot diagnostics on.
    - Guest: `60-net.rules` masked (ADR-034), Tailscale 1.104.7, forwarding on, firewalld inactive.
    - **Auto-shutdown 01:00 UTC+4** with an email 30 min before (first trigger not verified yet).
    - With it: NIC `gw-01297`, OS disk (Standard SSD, 10 GB), `pip-gw-01`, schedule `shutdown-computevm-gw-01`
      (tags missing).
  - Budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson).
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` (Windows app). `gw-01` joined as `tag:subnet-router`, key expiry disabled, both routes
    auto-approved, direct connection.
- vCPU usage: **2 of 33** (deallocated `gw-01` still counts). Running VMs: none.

## Done recently (2026-11-24, session 06)
- **ISS-016 resolved.** Found through the Serial Console (GRUB `rd.break` + `chroot`) and the guest's own logs:
  - RHEL's `60-net.rules` (`rename_device`) renames the MANA VF by MAC from the 2nd boot on.
  - The failed rename discards `NM_UNMANAGED`, so NetworkManager puts the IP on the VF.
  - Fix: masked `60-net.rules`. Proven after a reboot and after a deallocate/start.
- **ADR-034:** this mask is the baseline for every Rocky 9 VM (how to apply it at creation: Phase 2).
- Tailscale: part 1 had run by itself (queued Run Command). Part 2: `tailscale up` with a one-off tagged key.
- Tests from the laptop:
  - `tailscale ping` is direct
  - `ping 10.10.5.10`
  - `Resolve-DnsName` / `getent` → 10.10.5.10 (Windows `nslookup` ignores the NRPT)
  - `ssh gw-01` with the host key checked; `sshd -T`: key-only
- Auto-shutdown set (01:00 UTC+4). A 2-minute-lead test didn't fire within 3 min; the test was skipped.
- New Draft notes `azure/accelerated-networking-mana`, `azure/serial-console-rescue`; the Tailscale note gained
  control plane vs data plane.

## Next steps
**Working style from now on** (Samir's feedback, session 06): model first, short commands, Samir predicts or writes
them. No ready-made multi-line scripts by default.
1. Start `gw-01`:
   - Does it rejoin the tailnet by itself (open Check)?
   - ADR-034 post-start check (`eth1` has no IP, `NM_UNMANAGED=1`).
2. Auto-shutdown:
   - Test with a lead of more than 10 minutes until `PowerState/deallocated` (ADR-027).
   - Add the ADR-022 tags to `shutdown-computevm-gw-01` (`az tag update --operation Merge`).
3. `scripts/` lab start/stop/status by tag (no cost output: ISS-014), including the ADR-034 post-start check.
4. Tailscale hands-on revisit:
   - `tailscale netcheck`, direct vs DERP
   - MagicDNS vs split DNS
   - how the repo policy file relates to the console
   - the open Check: why `gw-01`'s SSH replies pass without a grant from the tag
5. Samir: review the Draft notes (now 7) and the scaffold before the repo goes public.
6. Diagrams: Phase 1 network diagram in `network.md` (reuse session 06's Mermaid); fix the laptop arrow in
   `topology.md`.
7. Later:
   - TODO (phase 1): check the tags on the NIC, OS disk and `pip-gw-01`
   - `dnf update` on `gw-01` (new kernel → `lsinitrd` check per ADR-034)
   - TODO (phase 6): `PermitRootLogin no` in one SSH baseline for every node

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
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
| Regional vCPUs used | 2 / 33 (`gw-01`, deallocated) |
| Dsv6 / Dsv7 family | 2 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | OS disk ~$1.20/month, `pip-gw-01` $3.65/month, DNS zone ~$0.50/month; `gw-01` compute $0.121/h only while running |
| Today | `gw-01` ran ≈ 6.5 h (≈ $0.80), much of it parked at `rd.break` during a long docs check |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked today) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: fixed ≈ $5.35/month + $0.121/h while `gw-01` runs. Phase 2+: + NAT gateway ~$36.50/month |
