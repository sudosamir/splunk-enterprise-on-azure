# Network

Design for `vnet-splunklab-gwc` (Germany West Central). Principles:
[ADR-011](../decisions.md#adr-011-network-one-vnet-subnet-per-tier-nsg-per-subnet) (subnet per tier, NSG per subnet)
and [ADR-012](../decisions.md#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes)
(Tailscale, no public IPs on Splunk nodes). Names/IPs are **Proposed** until Phase 1 (ADR-022).

## Address plan (Proposed)
VNet `10.10.0.0/16`. Azure reserves 5 addresses per subnet (.0 network, .1 gateway, .2–.3 DNS, last = broadcast),
so the first usable host is `.4`. The /24s are oversized but readable.

| Subnet | CIDR | VMs (hostname = Azure VM name) | Static IP |
|---|---|---|---|
| `snet-mgmt` | 10.10.1.0/24 | `splk-mgmt-01` (Cluster Manager + SHC Deployer) | 10.10.1.11 |
| | | `splk-mgmt-02` (Deployment Server + MC + License Manager) | 10.10.1.12 |
| `snet-idx` | 10.10.2.0/24 | `splk-idx-01`, `splk-idx-02`, `splk-idx-03` | 10.10.2.11–13 |
| `snet-search` | 10.10.3.0/24 | `splk-sh-01` (later `splk-sh-02`, `splk-sh-03`) | 10.10.3.11–13 |
| `snet-ingest` | 10.10.4.0/24 | `splk-hf-01` | 10.10.4.11 |
| `snet-access` | 10.10.5.0/24 | `gw-01` (Tailscale subnet router) | 10.10.5.10 |
| `snet-endpoints` | 10.10.10.0/24 | optional cloud endpoints | 10.10.10.x |
| remote (tailnet) | 100.64.0.0/10 (Tailscale CGNAT) | laptop, VMware lab (GOAD etc.), VPS | via Tailscale |

TODO (phase 2): decide where the standalone `splk-sa-01` lives (e.g. `snet-search`, 10.10.3.21) if it is throwaway.

## Ports and flows
Conventional defaults. **Verify each against 10.6 docs when implementing** and record the source here.
| Port | Proto | From → To | Purpose | Phase | Verified |
|---|---|---|---|---|---|
| 22 | TCP | tailnet (laptop) → all VMs | SSH (key auth only) | 1 | TODO (phase 1) |
| 8000 | TCP | tailnet → search heads, MC (and standalone) | Splunk Web | 2 | TODO (phase 2) |
| 8089 | TCP | SH → peers; CM ↔ peers/SHs; DS ← clients; MC → all; LM ← peers | splunkd management/REST | 2–5 | TODO (phase 3) |
| 9997 | TCP | UFs/HF → indexers | S2S forwarding (convention) | 2–3 | TODO (phase 2) |
| 9887 | TCP | peer ↔ peer | Indexer cluster replication (configurable) | 4 | TODO (phase 4) |
| TBD | TCP | SHC member ↔ member | SHC replication (choose in Phase 5) | 5 | TODO (phase 5) |
| 8088 | TCP | sources → HF or indexers | HEC (location TBD) | 2–3 | TODO (phase 2) |
| 8191 (+ local KV store ports) | TCP | SHC members ↔ members | KV store. 10.6 uses PostgreSQL; the `[kvstore] port` default is still 8191 and newer KV store versions also use 5432–5435, 6432, 8008, 2379, 2380. Which ones must be reachable between nodes is **unverified** | 2/5 | TODO (phase 5) |
| 514 or high port | TCP preferred / UDP | appliances → syslog server on HF | Syslog (Splunk 10.6: use a syslog server; TCP where possible) | 3 | TODO (phase 3) |
| 443 out, 3478/UDP out (41641/UDP in optional) | | `gw-01` → internet | Tailscale control plane, DERP, STUN (direct connections) | 1 | Tailscale KB 1082 |

Remember the **host firewall** too: Rocky 9 ships with firewalld enabled. Open the same ports there as in the NSGs.

## NSG rule matrix
TODO (phase 1): fill in per NSG. Design rules:
- One NSG per subnet (`nsg-<tier>`).
- Explicit **allow** rules for the flows above (source = subnet CIDR or tailnet range), then an explicit **deny**
  for `VirtualNetwork` → `VirtualNetwork` at a priority *above* the default **AllowVNetInBound (65000)**,
  e.g. 4000. Without that deny, the default rule allows everything inside the VNet.
- Default rules for reference:
  - Inbound: AllowVNetInBound 65000, AllowAzureLoadBalancerInBound 65001, DenyAllInbound 65500.
  - Outbound: AllowVnetOutBound 65000, AllowInternetOutBound 65001, DenyAllOutBound 65500.
- The `VirtualNetwork` service tag also covers peered/connected ranges and **UDR prefixes**. A UDR for 100.64.0.0/10
  would make tailnet traffic count as "VirtualNetwork".

| NSG | Priority | Direction | Source | Destination | Port | Action | Purpose |
|---|---|---|---|---|---|---|---|
| `nsg-access` | | | | | | | TODO (phase 1) |
| `nsg-mgmt` | | | | | | | TODO (phase 3) |
| `nsg-idx` | | | | | | | TODO (phase 3) |
| `nsg-search` | | | | | | | TODO (phase 3) |
| `nsg-ingest` | | | | | | | TODO (phase 3) |
| `nsg-endpoints` | | | | | | | TODO (optional) |

Sources:
- NSG overview: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview>
- Service tags: <https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview>
- VNet FAQ (reserved IPs): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq>

## Tailscale design
- `gw-01` runs Tailscale as a **subnet router** advertising `10.10.0.0/16`. The route is approved in the Tailscale admin console.
- Linux prerequisites: `net.ipv4.ip_forward = 1` (and the IPv6 equivalent) in `/etc/sysctl.d/99-tailscale.conf`.
- The laptop, the VMware lab hosts (or a router VM there) and the VPS join the tailnet. Splunk nodes do **not** run Tailscale (by default).
- Only outbound connectivity is required (TCP 443, UDP 3478). Inbound UDP 41641 on `gw-01` is optional and allows
  direct (non-relayed) connections, but only with a public IP on `gw-01`.

### Open questions (decide in Phase 1, revisit in Phase 3)
1. **SNAT vs real source IPs.** By default *"Tailscale uses source network address translation (SNAT)"*, so traffic *"appears to come from the router itself"*.
   - Harmless for SSH/Web/S2S. But syslog from remote devices would arrive at the HF with source `10.10.5.10`.
   - Options:
     - a. keep SNAT and rely on hostnames inside syslog messages
     - b. `--snat-subnet-routes=false` (Linux only) + an Azure route table sending 100.64.0.0/10 to `gw-01`, plus IP forwarding on
       `gw-01`'s NIC (this Azure part is our inference, to verify)
     - c. Tailscale on the HF itself
2. **Advertise 168.63.129.16/32 and split DNS** (`internal.cloudapp.net`) as Tailscale's Azure guide does? Depends on the DNS decision.
3. **Single router** = single point of failure. Acceptable for a lab; a second router (HA) is not needed.

Sources:
- Subnet routers: <https://tailscale.com/kb/1019/subnets>
- Azure Linux VM guide: <https://tailscale.com/kb/1142/cloud-azure-linux>
- Azure reference architecture: <https://tailscale.com/kb/1314/azure-reference-architecture>
- Firewall ports: <https://tailscale.com/kb/1082/firewall-ports>

## Outbound internet (open decision, Phase 1)
VMs need outbound for `dnf`, Splunk downloads and Tailscale.
- **Since 2026-04-01 the portal creates new VNets with private subnets** (no default outbound access). Some explicit method is required.
- See [`azure-environment.md`](../azure-environment.md#default-outbound-access-phase-1-decision-input).

| Option | Pros | Cons |
|---|---|---|
| NAT gateway on the subnets | Microsoft-recommended; simple; no VM involved | Billed per hour while it exists (plus data); **hard NAT** → Tailscale falls back to DERP relays |
| Standard public IP on `gw-01` only (outbound-only NSG; optional UDP 41641 in) + others via a NAT gateway or via `gw-01` | Tailscale direct connections; `gw-01` isn't a Splunk node | Public IP billed while it exists; needs a careful NSG |
| `gw-01` as NAT router for the other subnets (UDR 0.0.0.0/0 → `gw-01`, IP forwarding) | Cheapest; most learning | Single point of failure; `gw-01` itself still needs a public IP or NAT; UDR + `VirtualNetwork` tag interaction |
| Standard LB outbound rules | Documented option | Overkill for a lab |

TODO (phase 1): verify current pricing, then decide and record an ADR.

## DNS (open decision, Phase 1)
- **Azure Private DNS zone with auto-registration:**
  - One registration zone per VNet; VMs only, primary NIC, A records only (no PTR).
  - Records are removed when a VM is deleted or stopped.
  - Docs: <https://learn.microsoft.com/en-us/azure/dns/private-dns-autoregistration>
- **`/etc/hosts`** on each node: simple, but manual and drifts.
- Either way: **avoid `.local`**, which is reserved for mDNS.
- TODO (phase 1): decide and record an ADR, including how tailnet clients resolve lab names.
