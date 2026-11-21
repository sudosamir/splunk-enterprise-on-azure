# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-21

## Where we are
- **Phase 1: Azure foundations**, in progress. Done: budget, RG, VNet + subnets. **Next: NSG design (step 4).**
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–3)

## Lab state
- Azure resources: `rg-splunklab-gwc` › `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, **no NSGs yet**);
  budget `budget-splunklab-monthly`; `NetworkWatcherRG` (auto-created by Azure, leave it).
- vCPU usage: **0 of 33**. Running VMs: none. **Nothing billing** (all of the above is free).

## Done recently (2026-11-21)
- Phase 0 closed (hook on, `--all` leak check clean).
- ADR-022 Accepted (names, tags, IP plan, `labadmin`; `role=shared`/`network` for non-VM resources).
- ADR-023 Accepted: NAT gateway for the Splunk subnets (Phase 2), public IP on `gw-01`.
- Budget €50/month (alerts 50/80/100 % actual, 100 % forecast). RG + VNet built and CLI-verified.
- ISS-010: tag key `"owner "` with a trailing space, fixed.
- Notes drafted: `notes/azure/outbound-and-private-subnets.md`, `notes/azure/cost-and-budgets.md`.

## Next steps
1. Samir: review the two Draft notes; review the scaffold before the repo goes public.
2. Check on 2026-11-22/23: November cost should stop near €13 (old resources deleted). If it climbs, something bills.
3. NSG rule matrix in `docs/architecture/network.md` (Phase 1: `nsg-access` for `gw-01`, baseline for the others),
   then build NSGs and associate them with the subnets.
4. Decide `gw-01` size and DNS approach, then build `gw-01` + `pip-gw-01` + Tailscale; test auto-shutdown deallocation.

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| NSG rules for `nsg-access` (UDP 41641 inbound or not) | Phase 1 (step 4) | ADR-023: no other inbound from the internet |
| DNS approach (Azure Private DNS auto-registration vs `/etc/hosts`; no `.local`) | Phase 1 | |
| gw-01 size: B1ls (0.5 GB) vs B1s (1 GB) | Phase 1 | `dnf` on 0.5 GB is a risk; B-series v1 is EOL/capacity-restricted (D2s_v3 fallback) |
| NAT gateway SKU (Standard vs StandardV2) | Phase 2 | Same price; verify regional support (ADR-023) |
| Tailscale SNAT vs real source IPs for syslog | Phase 1/3 | See `docs/architecture/network.md` |
| Standalone VM: throwaway `splk-sa-01` vs reuse | Phase 2 | Recommendation: throwaway |
| HEC location (HF vs indexers) | Phase 3 | |
| Syslog approach on HF (SC4S vs rsyslog/syslog-ng → files → UF/HF) | Phase 3 | |
| RF/SF | Phase 4 | Default RF=3/SF=2 |
| SHC replication port | Phase 5 | |

## Quota & cost snapshot
| Item | Value |
|---|---|
| Regional vCPUs used | 0 / 33 |
| Dsv6 / Dsv7 / BS family | 0 / 10 each |
| Billing resources | none |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected fixed cost | Phase 1: `pip-gw-01` ~$3.65/month (+ `gw-01` disk). Phase 2+: + NAT gateway ~$36.50/month |
