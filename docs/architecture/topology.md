# Topology

Final target topology (after Phase 5), with the phase in which each node appears. The build is phased
([ADR-009](../decisions.md#adr-009-phased-build-simplest-first)). Names and IPs:
[ADR-022](../decisions.md#adr-022-naming-tagging-address-plan-and-admin-user) (Accepted).

## Roles
| Node | Role(s) | Subnet | Phase | Decision |
|---|---|---|---|---|
| `gw-01` | Tailscale subnet router (advertises 10.10.0.0/16) | `snet-access` | 1 | ADR-012 |
| `splk-sa-01` *(if throwaway)* | Standalone Splunk (all-in-one) | `snet-search` or own | 2 | open |
| `splk-idx-01` | Indexer → cluster peer (Phase 4) | `snet-idx` | 3 | ADR-015 |
| `splk-idx-02`, `splk-idx-03` | Indexer cluster peers | `snet-idx` | 4 | ADR-015 |
| `splk-sh-01` | Search head → SHC member (Phase 5) | `snet-search` | 3 | ADR-014 |
| `splk-sh-02`, `splk-sh-03` | SHC members | `snet-search` | 5 | ADR-014 |
| `splk-mgmt-01` | Cluster Manager + SHC Deployer | `snet-mgmt` | 4 (Deployer: 5) | ADR-013 |
| `splk-mgmt-02` | Deployment Server (agent management) + Monitoring Console + License Manager | `snet-mgmt` | 3 | ADR-013 |
| `splk-hf-01` | Heavy forwarder (syslog server in front, API inputs, HEC TBD) | `snet-ingest` | 3 | ADR-016 |
| Remote: GOAD DC01/DC02/SRV02, VPS, other VMs | Universal Forwarders / syslog sources | tailnet | 2–3 | ADR-017 |

## Colocation rules we rely on (Splunk 10.6)
| Rule | Why it matters here | Source |
|---|---|---|
| **Never** colocate the deployment server (agent management) with a cluster manager | That's why DS and CM sit on different VMs (`mgmt-02` vs `mgmt-01`) | [Plan an agent management deployment](https://help.splunk.com/en/splunk-enterprise/administer/update-your-deployment/10.6/configure-the-agent-management-system/plan-a-deployment) |
| The DS may host the LM, MC or SHC deployer **only if it has ≤ 50 agents** | `mgmt-02` hosts DS + MC + LM; the lab has ~10 agents | same |
| The deployer must run on a **separate instance from any SHC member** | Deployer lives on `mgmt-01`, not on `sh-0x` | [SHC system requirements](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/system-requirements-and-other-deployment-considerations-for-search-head-clusters) |
| The deployer *may* share the CM's instance, **depending on the CM's load** | Fine at lab scale; recheck if the CM gets busy | same + [colocation table](https://help.splunk.com/en/splunk-enterprise/administer/distributed-deployment-manual/10.6/overview-of-splunk-enterprise-distributed-deployments/components-that-help-to-manage-your-deployment) |
| MC: not on an SHC member or a production SH; OK on a DS with < 50 clients or on the LM | MC on `mgmt-02` | [Which instance should host the console](https://help.splunk.com/en/splunk-enterprise/administer/monitor/10.6/configure-the-monitoring-console/which-instance-should-host-the-console) |
| HA SHC needs **≥ 3 members** | `sh-01..03` | SHC system requirements |
| Don't use the DS for indexer peers or SHC members | DS → UFs + HF only; CM → peers; Deployer → SHC | Plan an agent management deployment |

## Diagram (final target)
Solid arrows = **data/search traffic**, dashed arrows = **control/management traffic**. `Pn` = phase the node appears.

```mermaid
flowchart LR
  subgraph REMOTE["Remote (tailnet)"]
    laptop["Laptop<br/>admin: SSH, Splunk Web"]
    goad["GOAD DC01/DC02/SRV02<br/>UF (P2–3)"]
    vps["VPS<br/>UF + syslog (P3)"]
  end

  subgraph VNET["Azure · vnet-splunklab-gwc · 10.10.0.0/16 · Germany West Central"]
    subgraph ACCESS["snet-access"]
      gw["gw-01<br/>Tailscale subnet router (P1)"]
    end
    subgraph INGEST["snet-ingest"]
      hf["splk-hf-01<br/>heavy forwarder (P3)"]
    end
    subgraph IDX["snet-idx · indexer cluster"]
      idx1["splk-idx-01 (P3)"]
      idx2["splk-idx-02 (P4)"]
      idx3["splk-idx-03 (P4)"]
    end
    subgraph SEARCH["snet-search · search head cluster"]
      sh1["splk-sh-01 (P3)"]
      sh2["splk-sh-02 (P5)"]
      sh3["splk-sh-03 (P5)"]
    end
    subgraph MGMT["snet-mgmt"]
      m1["splk-mgmt-01<br/>Cluster Manager (P4)<br/>SHC Deployer (P5)"]
      m2["splk-mgmt-02<br/>Deployment Server · MC · License Manager (P3)"]
    end
  end

  %% data / search flows (solid)
  goad -->|"S2S 9997 via tailnet"| gw
  vps -->|"syslog / S2S via tailnet"| gw
  gw -->|"S2S 9997"| IDX
  gw -->|"syslog"| hf
  hf -->|"S2S 9997, load-balanced"| IDX
  SEARCH -->|"distributed search 8089"| IDX
  idx1 <-->|"replication 9887"| idx2
  idx2 <-->|"replication 9887"| idx3

  %% control / management flows (dashed)
  laptop -.->|"SSH, Splunk Web via tailnet"| gw
  gw -.->|"SSH 22 (every node), Web 8000"| SEARCH
  gw -.->|"SSH 22, Web 8000 (MC)"| MGMT
  m1 -.->|"bundle push, peer mgmt 8089"| IDX
  m1 -.->|"peer list to search heads 8089"| SEARCH
  m1 -.->|"deployer push 8089"| SEARCH
  m2 -.->|"deployment apps 8089 (agents poll)"| hf
  m2 -.->|"deployment apps 8089 (via tailnet)"| REMOTE
  m2 -.->|"MC REST + license peers 8089"| IDX
  m2 -.->|"MC REST + license peers 8089"| SEARCH
```

Notes on the diagram:
- The laptop's tunnel (WireGuard) ends at `gw-01`; SSH and Splunk Web sessions end on the **nodes behind it**. SSH goes to
  every node; only the search and management arrows are drawn. The Phase 1 network, port by port:
  [`network.md`](network.md#diagram-phase-1-as-built).
- Remote UFs reach the indexers **through `gw-01`** (subnet router). With Tailscale's default SNAT, Azure nodes see
  `gw-01`'s IP as the source (ADR-012).
- Deployment clients **poll** the DS (client-initiated on 8089). The arrow shows the control relationship, not who opens the connection.
- The LM/MC relationship covers every Splunk instance (license peers report to the LM; the MC queries all over REST).
- Ports are the conventional defaults. Verify each against 10.6 docs when implementing ([`network.md`](network.md#ports-and-flows)).

## Data flow conventions
- UFs on endpoints → indexers (load-balanced; indexer discovery from Phase 4), or → HF where parsing/routing is needed.
- Syslog/appliances → syslog server on the HF → indexers (load-balanced across all peers).
- Search heads fan out to all peers. From Phase 4 the CM tells search heads the peer list.
- The DS manages UFs and the HF **only**.
