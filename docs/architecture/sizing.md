# Sizing

VM size per role, quota math per phase, and why lab sizes are far below Splunk's reference hardware.
Decision: [ADR-018](../decisions.md#adr-018-vm-sizing-per-role). Limits: [`azure-environment.md`](../azure-environment.md).

## Constraints
- Policy: max **2 vCPU / 8 GB** per VM; allowed sizes `b1s, b1ms, b2s, b2ms, d2s_v3, b1ls, d2s_v5, d2as_v5, d2s_v6, d2s_v7`.
- Quota: **33** regional vCPUs; **10 per VM family** (DSv5/DASv5 = 0). **Deallocated VMs count.**
- Disks: **Standard SSD only**.
- **B-series v1 lifecycle risk:** EOL, capacity-restricted since July 2026. Test deployability with `gw-01` in Phase 1.
  Fallback below.

## Size per role
| Role | Size | vCPU / RAM | Family | Why |
|---|---|---|---|---|
| Indexers `idx-01..03` | D2s_v6 | 2 / 8 GiB | Dsv6 | Steady indexing load → non-burstable. No temp disk; NVMe + Gen2 image. Separate Standard SSD data disk for indexes |
| Search heads `sh-01..03` | D2s_v7 | 2 / 8 GiB | Dsv7 | Steady search load → non-burstable; NVMe-only images, Gen2 |
| `mgmt-01`, `mgmt-02`, `hf-01` | B2ms | 2 / 8 GiB | BS | Mostly idle → burstable (baseline 30%, credits bank while idle) |
| `gw-01` | B1s (preferred) or B1ls | 1 / 1 GiB (B1ls: 0.5 GiB) | BS | Routing only; 0.5 GiB is likely too little for `dnf` on Rocky 9 |
| Standalone `splk-sa-01` (Phase 2, if throwaway) | TODO (phase 2): D2s_v6 suggested (indexing + search on one box) | 2 / 8 GiB | Dsv6 | |
| Optional cloud endpoints | Linux B1s, Windows B2s | 1/1, 2/4 | BS | Small |

## Quota budget per phase
Counting VMs that **exist** (running or deallocated).

| Phase | VMs existing | Dsv6 | Dsv7 | BS | Regional |
|---|---|---|---|---|---|
| 1 Foundations | gw-01 | 0 | 0 | 1 | **1** |
| 2 Standalone | + splk-sa-01 [+ optional Linux endpoint] | 2 | 0 | 1 [+1] | **3** [4] |
| 3 Distributed | gw-01, idx-01, sh-01, mgmt-02, hf-01 (standalone deleted) | 2 | 2 | 5 | **9** |
| 4 Indexer cluster | + idx-02, idx-03, mgmt-01 | 6 | 2 | 7 | **15** |
| 5 Search head cluster | + sh-02, sh-03 | 6 | 6 | 7 | **19** |
| Limits | | 10 | 10 | 10 | 33 |

- BS reaches 7 of 10 in Phase 5, leaving room for one Linux B1s (+1) and one Windows B2s (+2) cloud endpoint, and then BS is full.
- If the standalone VM is kept into Phase 3, add 2 to Dsv6/regional.

### Fallback if B-series can't be deployed
`mgmt-01`, `mgmt-02`, `hf-01`, `gw-01` on **D2s_v3** (DSv3 family). Phase 5: Dsv6 6, Dsv7 6, DSv3 8 of 10 → regional **20 of 33**.
Costs more (non-burstable, and `gw-01` would get 2 vCPU / 8 GiB). Cloud endpoints would then compete for the last DSv3 slot.

## Splunk reference hardware vs this lab
Splunk 10.6 reference hardware (production):
| Role | Spec |
|---|---|
| Indexer (minimum) | 12 physical cores or 24 vCPU at ≥ 2 GHz, 12 GB RAM |
| Indexer (mid-range) | 24 physical cores / 48 vCPU, 64 GB RAM |
| Indexer (high-performance) | 48 physical cores / 96 vCPU, 128 GB RAM |
| Search head (minimum) | 16 physical cores or 32 vCPU at ≥ 2 GHz, 12 GB RAM |

Source: <https://help.splunk.com/en/splunk-enterprise/get-started/deployment-capacity-manual/10.6/performance-reference/reference-hardware>

Why 2 vCPU / 8 GB is acceptable here:
- Reference hardware targets production ingest (tens to hundreds of GB/day) and many concurrent users. This lab
  ingests **< 1 GB/day** with **one user**.
- Search concurrency is the real limit: roughly **one core per concurrent search**. A 2-vCPU search head
  allows very few concurrent searches (scheduled + ad hoc). Watch it in the Monitoring Console, and keep scheduled searches few.
- Expect slow searches on bigger time ranges and slow bundle replication. This is a learning environment, not a benchmark.
- Expect Splunk to log warnings about being below the recommended resources.

## When to resize
- Skipped scheduled searches or queued searches in the MC → reduce scheduled searches first. Resizing isn't possible within the policy anyway.
- B2ms CPU credits draining on the HF or the CM (Azure metric *CPU Credits Remaining*) → move that role to D2s_v3.
- Index volume filling → grow the data disk (Standard SSD) before hitting `minFreeSpace` (server.conf `[diskUsage]`, default 5000 MB).

## Cost
TODO (phase 1): record per-hour prices for these sizes in Germany West Central (Azure pricing calculator), plus
disk prices, and estimate cost per working hour for each phase.
