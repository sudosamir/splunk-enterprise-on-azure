# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-21

## Where we are
- **Phase 0: Repo & memory system**, in progress (scaffold written, first commit pending).
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)

## Lab state
- Azure resources: **none** (all old resource groups deleted 2026-11-21; an empty `NetworkWatcherRG` may exist, leave it).
- vCPU usage: **0 of 33** regional (family quotas 10 each). **Nothing billing.**
- Running VMs: none.

## Done recently
- Planning complete: 21 decisions recorded (ADR-001…021) + naming/IP plan proposed (ADR-022).
- Regional vCPU quota raised 10 → 33 (2026-11-21).
- Tools ready in WSL (az, git, gh, jq, Claude Code). Developer license on hand, SSH key `~/.ssh/splunk-lab` created.
- Private GitHub repo created and cloned; Phase 0 scaffold written.

## Next steps
1. Finish Phase 0: review scaffold, enable pre-commit hook, first commit, push.
2. Phase 1 kickoff:
   - Verify current default-outbound-access behavior for new VNets → outbound ADR.
   - Confirm naming/tagging/IP plan (ADR-022).
   - Budget alert + auto-shutdown approach.
   - Build RG + VNet + subnets in the portal, logging every setting in `infra/azure/portal-build-log.md`.

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| Outbound internet method (NAT GW / gw-01 as NAT / public IP on gw-01 / other) | Phase 1 | Verify MS Learn first; gw-01 itself needs outbound for Tailscale |
| DNS approach (Azure Private DNS auto-registration vs `/etc/hosts`; no `.local`) | Phase 1 | |
| Naming, tagging, IP plan, admin user (ADR-022, Proposed) | Phase 1 | Confirm before first resource |
| gw-01 size: B1ls (0.5 GB) vs B1s (1 GB) | Phase 1 | `dnf` on 0.5 GB is a risk |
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
