# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-24

## Where we are
- **Phase 1: Azure foundations**, in progress. Done: budget, RG, VNet + subnets, NSGs (ADR-024), `gw-01` decisions
  (ADR-025 to ADR-029), **tailnet policy (ADR-032)**, **Private DNS zone + VNet link**, **`gw-01` built**.
- **Blocked by [ISS-016](issues.md):** `gw-01`'s VM agent is unresponsive since the private-IP change. On every boot
  since then, the MANA VF `eth1` gets 10.10.5.10 and the preferred routes. The Tailscale bootstrap (Run Command)
  waits for the fix.
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–6 done; planned: 7 NAT gateway)

## Lab state
- Azure (`rg-splunklab-gwc`):
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG)
  - Private DNS zone `splunklab.internal` + `link-vnet-splunklab-gwc` (autoregistration on)
  - **`gw-01`: deallocated.** D2s_v6, `resf` 9-base 9.9.20261112, static 10.10.5.10, NIC NSG None, Trusted launch,
    boot diagnostics on, **Auto-shutdown not set yet**. With it: NIC `gw-01297`, OS disk (Standard SSD), `pip-gw-01`.
  - Budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- Tailscale (Personal plan):
  - Policy from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson); its save-time tests pass.
  - MagicDNS on; split DNS `splunklab.internal` → 168.63.129.16.
  - Laptop `mrsudo` joined as a user device. `gw-01` not joined yet.
- vCPU usage: **2 of 33** (deallocated `gw-01` still counts). Running VMs: none.
  Billing: OS disk (~$1.20/month), `pip-gw-01` ($3.65/month), DNS zone (~$0.50/month).

## Done recently (2026-11-23, gw-01 build session)
- Cost forecast check answered; [`cost-and-budgets`](../notes/azure/cost-and-budgets.md) gained the "forecast lags
  changes" gotcha.
- ADR-032: `tag:subnet-router`, least-privilege grants, `autoApprovers` for both routes, policy file in the repo.
  - The first save was rejected (ISS-015: placeholder brackets).
  - The second save passed both tests. That proves a grants-only policy is deny by default.
- Build log 5: Private DNS zone and VNet link (the link's tags were added with `az tag update --operation Merge`).
- Build log 6: `gw-01` built in the portal's preview Create-VM experience.
  - New dedicated key `~/.ssh/splunk-lab`.
  - Static IP set on the NIC afterwards. That change is a deallocate/start, and the DNS record followed it (verified).
- Run Command bootstrap (part 1, [`infra/tailscale/gw-01-bootstrap.sh`](../infra/tailscale/gw-01-bootstrap.sh))
  never ran: the agent was unresponsive (ISS-016). Diagnosed from the serial log over 3 boots.

## Next steps
1. **ISS-016, docs first:** `docs-verifier` on MANA / accelerated networking with cloud-init and NetworkManager on
   RHEL-family images. Then either:
   - get in-guest evidence through the serial console (GRUB), and fix the guest config; or
   - recreate `gw-01` with 10.10.5.10 set at creation (`az vm create --private-ip-address`).

   Either way, test a deallocate/start before trusting it (decision below).
2. Bootstrap:
   - Run Command part 1: first-boot checks, then decide on firewalld masquerade.
   - Generate the auth key: one-off, **not** ephemeral, `tag:subnet-router`, 1 day, pre-approved.
   - Part 2: `tailscale up` (typed in the portal only). The routes should auto-approve.
3. Tests:
   - SSH over the tailnet (`~/.ssh/config` Host entry for `gw-01`)
   - `tailscale status` (direct or relay)
   - `nslookup gw-01.splunklab.internal` from the laptop
   - `dnf update` (outbound)
   - **Auto-shutdown on the blade**, and verify its first trigger deallocates (ADR-027)
4. `scripts/` lab start/stop/status by tag (no cost output: ISS-014).
5. Samir: review the five Draft notes (incl. the new `linux/tailscale-tailnet-policy`) and the scaffold before the
   repo goes public.
6. Diagrams (warm-up): Phase 1 network diagram in `network.md`; fix the laptop arrow in `topology.md`.
7. **Revisit after `gw-01` connects** (Samir's list):
   - how the repo policy file relates to the console
   - how a Tailscale connection really forms (control plane, DERP, direct)
   - Tailscale DNS (MagicDNS vs split DNS)
   - plus two open Checks: why SSH replies pass without a grant from the tag; whether `gw-01` rejoins after a start

## Blockers
- ISS-016 (see above). Workaround for now: none; `gw-01` stays deallocated.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| ISS-016 fix: repair the guest config vs recreate `gw-01` with the IP set at creation | next session | Docs check first; either way, test a deallocate/start |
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
| November cost | €13.18 to date (portal, 2026-11-23; forecast €20.75 and falling: the forecast lags the deleted pre-lab RGs) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: fixed ≈ $5.35/month + $0.121/h while `gw-01` runs. Phase 2+: + NAT gateway ~$36.50/month |
