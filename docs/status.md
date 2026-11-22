# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-22

## Where we are
- **Phase 1: Azure foundations**, in progress. Done: budget, RG, VNet + subnets, NSGs (ADR-024),
  **`gw-01` decisions (ADR-025 to ADR-029)**.
  **Next: Tailscale prep → Private DNS zone → build `gw-01` + Tailscale.**
- Phase 0 done. Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–4 done; planned:
  5 DNS zone, 6 `gw-01`, 7 NAT gateway)

## Lab state
- Azure resources: `rg-splunklab-gwc` › `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its
  NSG: `nsg-access`, `nsg-mgmt`, `nsg-idx`, `nsg-search`, `nsg-ingest`); budget `budget-splunklab-monthly`;
  `NetworkWatcherRG` (auto-created by Azure, leave it).
- vCPU usage: **0 of 33**. Running VMs: none. **Nothing billing** (all of the above is free).

## Done recently (2026-11-22, `gw-01` decision pack)
- ADR-025: image `resf:rockylinux-x86_64:9-base` (Gen2). Marketplace terms are accepted once (at the first Create).
  First-boot checks: agent *Ready*, MANA, NVMe.
- ADR-026: current-generation sizes only (supersedes ADR-018). `gw-01` gets D2s_v6. B-series v1 is not deployable
  (ISS-012).
- ADR-027: `lab-stop.sh` deallocates by tag, with Auto-shutdown as the safety net (test that it deallocates).
- ADR-028: SNAT stays on. Advertise `10.10.0.0/16,168.63.129.16/32`; `--accept-dns=false` on `gw-01`.
- ADR-029: Private DNS zone `splunklab.internal` with autoregistration; tailnet split DNS to 168.63.129.16.
- Cost check done: €13.18 November-to-date, all from pre-lab resource groups deleted on 2026-11-21. The CLI shows no
  cost data (ISS-014), so read costs in the portal.
- Note drafted: `notes/azure/vm-images-and-sizes.md`. `cost-and-budgets.md` updated (stop vs deallocate).
- ADR-031 (supersedes ADR-030): read-only commands and official-docs fetches run without prompts; interpreters
  (`python3`/`awk`/`sed`) still prompt; ask list extended; local settings cleaned (`Bash(az vm *)` removed).

## Next steps
1. **Tailscale prep** (docs first):
   - Add `tag:subnet-router` with `tagOwners` to the tailnet policy, and review the ACLs/grants.
   - Generate the one-off tagged auth key only at build time (never in the repo or in a file Claude reads).
2. **Build log step 5:** Private DNS zone `splunklab.internal` + VNet link with autoregistration, tag `role=network`
   (~$0.50/month: state the cost, get Samir's OK).
3. **Build log step 6:** `pip-gw-01` + `gw-01`. These are the **first billing resources: state the cost first.**
   - Settings:
     - image: resf 9-base (accept the terms at Create; record `exactVersion`)
     - size: D2s_v6
     - network: static 10.10.5.10, NIC NSG None
     - Auto-shutdown: local time zone, with email
   - Order: VM agent *Ready* → ADR-025 first-boot checks → Run Command bootstrap (ADR-028) → approve routes.
   - Tests:
     - SSH over the tailnet
     - `tailscale status` (direct or relay)
     - split DNS
     - Auto-shutdown leaves the VM deallocated
   - Then the `scripts/` lab start/stop/status scripts (no cost output: ISS-014).
4. Samir: review the four Draft notes (`outbound-and-private-subnets`, `cost-and-budgets`, `nsg`,
   `vm-images-and-sizes`), and review the scaffold before the repo goes public.
5. Diagrams (warm-up):
   - Add a Phase 1 network diagram to `network.md`: subnets + CIDRs, NSGs, `gw-01` + `pip-gw-01`, the Tailscale path.
   - Fix the laptop arrow in `topology.md`: "SSH 22, Web 8000" goes *through* `gw-01` to the nodes.

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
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
| Regional vCPUs used | 0 / 33 |
| Dsv6 / Dsv7 family | 0 / 10 each (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Billing resources | none (NSGs are free) |
| November cost | €13.18 to date (portal, 2026-11-22); should stay flat |
| Budget | `budget-splunklab-monthly`: €50/month; expires 2028-10-31 |
| Expected cost | Phase 1: `gw-01` $0.121/h while running; fixed ≈ $5–7/month (OS disk + `pip-gw-01` + DNS zone). Phase 2+: + NAT gateway ~$36.50/month |
