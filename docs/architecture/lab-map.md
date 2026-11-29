# Lab map

The whole lab in one picture, colored by state. Updated at every `/session-end` (mentoring rule "Session shape").
Details and the final target: [`topology.md`](topology.md) · network: [`network.md`](network.md) · plan:
[`../roadmap.md`](../roadmap.md).

> **Last updated:** 2026-11-29 (session 15) · Phase 2 (standalone Splunk)

```mermaid
flowchart LR
  subgraph REMOTE["Remote (tailnet)"]
    laptop["Laptop<br/>SSH, Splunk Web"]
    goad["GOAD DC01/DC02/SRV02<br/>Windows UF (P2)"]
    vps["VPS<br/>UF + syslog (P3)"]
  end

  subgraph AZ["Azure · rg-splunklab-gwc · vnet-splunklab-gwc 10.10.0.0/16"]
    subgraph ACCESS["snet-access"]
      gw["gw-01 · 10.10.5.10<br/>Tailscale subnet router"]
    end
    subgraph SEARCH["snet-search"]
      sa["splk-sa-01 · 10.10.3.21<br/>Splunk 10.6.2.5 standalone<br/>apps: lab_web_ssl, lab_alert_email"]
      idxapp["lab_indexes app<br/>first custom index (session 16)"]
      sh["splk-sh-01..03<br/>search heads / SHC (P3, P5)"]
    end
    subgraph IDX["snet-idx"]
      idx["splk-idx-01..03<br/>indexers / cluster (P3, P4)"]
    end
    subgraph MGMT["snet-mgmt"]
      m1["splk-mgmt-01<br/>CM + Deployer (P4, P5)"]
      m2["splk-mgmt-02<br/>DS + MC + LM (P3)"]
    end
    subgraph INGEST["snet-ingest"]
      hf["splk-hf-01<br/>heavy forwarder (P3)"]
    end
    nat["NAT gateway ng-splunklab-gwc<br/>(outbound for Splunk subnets)"]
    dns["Private DNS splunklab.internal"]
  end

  laptop -.->|"WireGuard / tailnet"| gw
  gw -.->|"SSH 22, Web 8000"| sa
  sa --- idxapp
  goad -->|"S2S 9997 (P2)"| gw
  vps -->|"syslog / S2S (P3)"| gw
  SEARCH --> nat
  IDX --> nat
  MGMT --> nat
  INGEST --> nat

  classDef built fill:#9ccfa0,color:#000,stroke:#3f7d45
  classDef next fill:#f6c177,color:#000,stroke:#b07a1e
  classDef later fill:#d9d9d9,color:#333,stroke:#888,stroke-dasharray: 4 3
  class laptop,gw,sa,nat,dns built
  class idxapp next
  class goad,vps,sh,idx,m1,m2,hf later
```

| Color | Meaning |
|---|---|
| Green | Built and working |
| Orange | Next session |
| Grey, dashed | Later phase (`Pn` = phase it appears in) |

- `splk-sa-01` is the throwaway standalone (ADR-036); it goes away when Phase 3 builds the distributed nodes.
- Both VMs are deallocated between sessions (`lab-stop`); the NAT gateway, public IPs, disks and DNS zone bill 24/7.
