# Sizing

VM size per role, quota math per phase, and why lab sizes are far below Splunk's reference hardware.
Decision: [ADR-026](../decisions.md#adr-026-vm-sizes-current-generation-only) (supersedes ADR-018).
Limits: [`azure-environment.md`](../azure-environment.md).

## Constraints
- Policy: max **2 vCPU / 8 GB** per VM; allowed sizes `b1s, b1ms, b2s, b2ms, d2s_v3, b1ls, d2s_v5, d2as_v5, d2s_v6, d2s_v7`.
- Quota: **33** regional vCPUs; **10 per VM family** (DSv5/DASv5 = 0). **Deallocated VMs count.**
- Disks: **Standard SSD only**.
- **B-series v1 is not deployable** on this subscription (`NotAvailableForSubscription`, ISS-012). **Dsv3** is End of
  Life and capacity-restricted. So: **current generation (v6/v7) only**.
- Usable: D2s_v6 and D2s_v7, both **2 vCPU / 8 GiB = the policy maximum**. Nothing bigger is possible; nothing smaller is usable.

## Size per role
| Role | Size | vCPU / RAM | Family | Why |
|---|---|---|---|---|
| `gw-01` | D2s_v6 | 2 / 8 GiB | Dsv6 | Smallest usable current-gen size; first test of image + NVMe + MANA |
| Standalone `splk-sa-01` (Phase 2, throwaway: ADR-036) | D2s_v6 | 2 / 8 GiB | Dsv6 | Indexing + search on one box. 64 GiB data disk at `/opt/splunk` (ADR-039) |
| Indexers `splk-idx-01..03` | D2s_v6 | 2 / 8 GiB | Dsv6 | No temp disk; NVMe + Gen2 image. Separate Standard SSD data disk for indexes |
| Search heads `splk-sh-01..03` | D2s_v7 | 2 / 8 GiB | Dsv7 | NVMe-only images, Gen2 |
| `splk-mgmt-01`, `splk-mgmt-02`, `splk-hf-01` | D2s_v6 or D2s_v7 | 2 / 8 GiB | Dsv6 / Dsv7 | TODO (phase 3): assign after the Dsv6/Dsv7 quota request |
| Optional cloud endpoints | only if quota allows | | | Endpoints stay mostly local (ADR-017) |

## Quota budget per phase
Counting VMs that **exist** (running or deallocated). "+ m/h" = the management/HF VMs placed in that family.

| Phase | VMs existing | Dsv6 | Dsv7 | Regional |
|---|---|---|---|---|
| 1 Foundations | gw-01 | 2 | 0 | **2** |
| 2 Standalone | + splk-sa-01 | 4 | 0 | **4** |
| 3 Distributed | gw-01, idx-01, sh-01, mgmt-02, hf-01 (standalone deleted) | 4 + m/h | 2 + m/h | **10** |
| 4 Indexer cluster | + idx-02, idx-03, mgmt-01 | 8 + m/h | 2 + m/h | **16** |
| 5 Search head cluster | + sh-02, sh-03 | 8 + m/h | 6 + m/h | **20** |
| Limits (today) | | 10 | 10 | 33 |

- Without a quota increase Phase 5 fits **exactly**: one management/HF VM on Dsv6 (10 of 10), two on Dsv7 (10 of 10).
  No headroom: `splk-sa-01` must be deleted before Phase 4, and no Azure cloud endpoints.
- **Before Phase 3:** request a Dsv6 and Dsv7 family quota increase (e.g. 10 → 16 each); regional 33 is enough.
  Free; Samir's and the admin's OK first (as for the regional raise, ADR-004).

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
- Observed on `splk-sa-01` (D2s_v6, Standard SSD; session 14): the health report's **IOWait** turns red about 2 min
  after each splunkd start (average iowait 13–23 % on 11-27; red threshold 3 %, `health.conf` `[feature:iowait]`
  defaults), then settles to yellow blips at 1–2 %. Defaults kept: a red at start-up is expected here. A lasting red on
  a busy indexer (Phase 4) would mean the disks can't keep up.

## When to resize
- Skipped scheduled searches or queued searches in the MC → reduce scheduled searches first. Resizing isn't possible within the policy anyway.
- No burstable sizes are in use, so CPU credits don't apply. A busy role can only move between D2s_v6 and D2s_v7.
- Index volume filling → grow the data disk (Standard SSD) before hitting `minFreeSpace` (server.conf `[diskUsage]`, default 5000 MB).

## Cost
Linux pay-as-you-go, Germany West Central (Azure Retail Prices API, queried 2026-11-22, USD):

| Item | Price |
|---|---|
| D2s_v6 | $0.121 / running hour |
| D2s_v7 | $0.152 / running hour |
| D2s_v3 (not used, End of Life) | $0.115 / running hour |
| Standard SSD E3 (16 GiB) / E4 (32 GiB) / E6 (64 GiB) | $1.20 / $2.40 / $4.80 per month, plus $0.002 per 10K transactions |
| Private DNS zone `splunklab.internal` | $0.50 per month + $0.40 per million queries |
| NAT gateway (Standard; StandardV2 the same per docs, ADR-037) | $0.045 / hour (≈ $32.85/month) + $0.045 per GB processed (queried 2026-11-26) |
| Standard static public IPv4 | $0.005 / hour (≈ $3.65/month). No StandardV2 IP meter in the API yet (2026-11-26) |

- Phase 1 running: `gw-01` $0.121/h. Fixed while it exists: OS disk (~$1.20–2.40) + `pip-gw-01` (~$3.65) + DNS zone ($0.50) ≈ **$5–7/month**.
- Phase 2 adds, while they exist: NAT gateway + its IP ≈ **$36.50/month** (if the StandardV2 IP costs the same), and
  for `splk-sa-01` an OS disk (~$1.20) + a 64 GiB data disk (E6, $4.80) ≈ **$6/month**. Fixed total ≈ **$48/month**.
  Compute: `gw-01` + `splk-sa-01` ≈ $0.24/h while both run.
- Phase 5 running (10 VMs): about **$1.3–1.4 per hour** compute, plus disks, the NAT gateway and public IPs.
- TODO (phase 3): data disk sizes and fixed cost per phase from Phase 3 on (decided when the indexers are sized).
