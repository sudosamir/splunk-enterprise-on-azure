# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-21

## Where we are
- **Phase 1: Azure foundations**, in progress. Done: budget, RG, VNet + subnets, **NSGs (ADR-024)**.
  **Next: `gw-01` decisions (size, image, DNS, auto-shutdown), then build `gw-01` + Tailscale.**
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–4)

## Lab state
- Azure resources: `rg-splunklab-gwc` › `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its
  NSG: `nsg-access`, `nsg-mgmt`, `nsg-idx`, `nsg-search`, `nsg-ingest`); budget `budget-splunklab-monthly`;
  `NetworkWatcherRG` (auto-created by Azure, leave it).
- vCPU usage: **0 of 33**. Running VMs: none. **Nothing billing** (all of the above is free).

## Done recently (2026-11-21, NSG session)
- ADR-024 Accepted: NSG baseline (Deny VNet inbound at 4000; SSH/ICMP only from `gw-01` 10.10.5.10/32; UDP 41641
  inbound to `gw-01`; default outbound), `gw-01` bootstrap via Run Command (no inbound SSH ever).
- 5 NSGs built and attached; CLI-verified with [`infra/azure/cli/nsg-verify.sh`](../infra/azure/cli/nsg-verify.sh).
  `nsg-search`/`nsg-ingest` created with [`nsg-baseline-create.sh`](../infra/azure/cli/nsg-baseline-create.sh).
- `network.md` NSG matrix filled; portal ⚠ on `Deny-VNet-Inbound` documented as expected (no load balancer).
- ISS-011: leak check flagged prose (the word "secret" followed by a colon) as a secret assignment; reworded.
- Note drafted: `notes/azure/nsg.md`. Mentoring rule: Checks as chat text, Decisions tappable (recommended first).

## Next steps
1. Samir: review the three Draft notes (`outbound-and-private-subnets`, `cost-and-budgets`, `nsg`); review the
   scaffold before the repo goes public.
2. Check on 2026-11-22/23: November cost should stop near €13 (old resources deleted). If it climbs, something bills.
3. `gw-01` decisions → ADRs: size, image, DNS approach, auto-shutdown (must **deallocate**), SNAT (likely keep the
   default; ADR-024's rules assume SNAT).
4. Tailscale prep: `tag:subnet-router` in the tailnet policy. Generate the one-off tagged auth key only at build
   time (never in the repo or in a file Claude reads).
5. Build `pip-gw-01` + `gw-01` (**first billing resources: state the cost first**): NIC NSG None, static 10.10.5.10.
   Check VM agent *Ready* → Run Command bootstrap → approve route → tests (SSH over tailnet, `tailscale status`
   direct vs relay, auto-shutdown deallocates). Then `scripts/` lab start/stop/status.

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| `gw-01` size | Phase 1 | Policy allows B1ls/B1s/B1ms/B2s/B2ms/D2s_v3/…; **Bsv2/Basv2/Bpsv2 quota = 0**, BS v1 = 10 (old, capacity-restricted); D2s_v3 fallback. Price via Retail Prices API |
| `gw-01` image: RESF vs CIQ publisher, URN (Gen2), VM agent included? | Phase 1 | ADR-006 says RESF official; Microsoft's Rocky page lists CIQ. Run Command needs the agent (ADR-024) |
| DNS approach (Azure Private DNS auto-registration vs `/etc/hosts`; no `.local`) | Phase 1 | Include how tailnet clients resolve lab names |
| Auto-shutdown approach (per-VM schedule and/or `scripts/lab-stop.sh`) | Phase 1 | Must deallocate, not just OS shutdown |
| Tailscale SNAT vs real source IPs for syslog | Phase 1/3 | ADR-024 rules assume SNAT; see `docs/architecture/network.md` |
| NAT gateway SKU (Standard vs StandardV2) | Phase 2 | Same price; verify regional support (ADR-023) |
| Standalone VM: throwaway `splk-sa-01` vs reuse | Phase 2 | Recommendation: throwaway |
| HEC location (HF vs indexers) | Phase 3 | |
| Syslog approach on HF (SC4S vs rsyslog/syslog-ng → files → UF/HF) | Phase 3 | |
| RF/SF | Phase 4 | Default RF=3/SF=2 |
| SHC replication port | Phase 5 | |

## Quota & cost snapshot
| Item | Value |
|---|---|
| Regional vCPUs used | 0 / 33 |
| Dsv6 / Dsv7 / BS family | 0 / 10 each (Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | none (NSGs are free) |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected fixed cost | Phase 1: `pip-gw-01` ~$3.65/month (+ `gw-01` disk). Phase 2+: + NAT gateway ~$36.50/month |
