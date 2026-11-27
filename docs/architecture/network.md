# Network

Design for `vnet-splunklab-gwc` (Germany West Central). Principles:
[ADR-011](../decisions.md#adr-011-network-one-vnet-subnet-per-tier-nsg-per-subnet) (subnet per tier, NSG per subnet)
and [ADR-012](../decisions.md#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes)
(Tailscale, no public IPs on Splunk nodes). Names/IPs: [ADR-022](../decisions.md#adr-022-naming-tagging-address-plan-and-admin-user) (Accepted).

## Address plan
VNet `10.10.0.0/16`. Azure reserves 5 addresses per subnet (.0 network, .1 gateway, .2–.3 DNS, last = broadcast),
so the first usable host is `.4`. The /24s are oversized but readable.

| Subnet | CIDR | VMs (hostname = Azure VM name) | Static IP |
|---|---|---|---|
| `snet-mgmt` | 10.10.1.0/24 | `splk-mgmt-01` (Cluster Manager + SHC Deployer) | 10.10.1.11 |
| | | `splk-mgmt-02` (Deployment Server + MC + License Manager) | 10.10.1.12 |
| `snet-idx` | 10.10.2.0/24 | `splk-idx-01`, `splk-idx-02`, `splk-idx-03` | 10.10.2.11–13 |
| `snet-search` | 10.10.3.0/24 | `splk-sh-01` (later `splk-sh-02`, `splk-sh-03`) | 10.10.3.11–13 |
| | | `splk-sa-01` (Phase 2 standalone, throwaway: ADR-036) | 10.10.3.21 |
| `snet-ingest` | 10.10.4.0/24 | `splk-hf-01` | 10.10.4.11 |
| `snet-access` | 10.10.5.0/24 | `gw-01` (Tailscale subnet router) | 10.10.5.10 |
| `snet-endpoints` | 10.10.10.0/24 | optional cloud endpoints | 10.10.10.x |
| remote (tailnet) | 100.64.0.0/10 (Tailscale CGNAT) | laptop, VMware lab (GOAD etc.), VPS | via Tailscale |

The standalone `splk-sa-01` lives in `snet-search` at 10.10.3.21, outside the search heads' range, and is deleted
before Phase 4 at the latest ([ADR-036](../decisions.md#adr-036-standalone-splunk-throwaway-splk-sa-01-in-snet-search)).

## Diagram: Phase 1 as built
Thick = the encrypted tunnel, thin = traffic inside the VNet or out of it, dashed = Tailscale control plane.
The target topology (all phases) is in [`topology.md`](topology.md#diagram-final-target).

```mermaid
flowchart LR
  laptop["Laptop<br/>Tailscale app"]
  cp["Tailscale control plane"]
  inet["Internet<br/>dnf, downloads"]

  subgraph AZ["Azure · Germany West Central"]
    pip["pip-gw-01<br/>public IP, 1:1 NAT"]
    dns["Azure DNS 168.63.129.16<br/>zone splunklab.internal"]
    subgraph VNET["vnet-splunklab-gwc · 10.10.0.0/16"]
      subgraph ACCESS["snet-access · 10.10.5.0/24 · nsg-access"]
        gw["gw-01 · 10.10.5.10<br/>subnet router, SNAT on"]
      end
      subgraph TIERS["Splunk subnets: private, no VMs yet"]
        mgmt["snet-mgmt · 10.10.1.0/24<br/>nsg-mgmt"]
        idx["snet-idx · 10.10.2.0/24<br/>nsg-idx"]
        search["snet-search · 10.10.3.0/24<br/>nsg-search"]
        ingest["snet-ingest · 10.10.4.0/24<br/>nsg-ingest"]
      end
    end
  end

  laptop ==>|"WireGuard, UDP 41641"| pip
  pip ==>|"nsg-access rule 100"| gw
  laptop -.->|"HTTPS 443"| cp
  gw -.->|"HTTPS 443"| cp
  gw -->|"outbound via pip-gw-01"| inet
  gw -->|"DNS 53 (split DNS)"| dns
  gw -->|"SSH 22, ICMP<br/>source 10.10.5.10"| mgmt & idx & search & ingest
  gw -->|"Splunk Web 8000"| search
```

- The laptop's SSH, ping and DNS travel **inside** the tunnel. `gw-01` decrypts them and sends them on with its own
  address (SNAT, ADR-028), so the tier NSGs allow 10.10.5.10 and not the laptop.
- No arrows between the Splunk subnets: `Deny-VNet-Inbound` (4000) blocks them until a flow gets its own allow rule.
- The Splunk subnets have no way out to the internet until the NAT gateway exists (Phase 2, ADR-023).

## Ports and flows
Conventional defaults. **Verify each against 10.6 docs when implementing** and record the source here.
| Port | Proto | From → To | Purpose | Phase | Verified | firewalld (ADR-044) |
|---|---|---|---|---|---|---|
| 22 | TCP | tailnet (laptop) → all VMs; NSGs see source `gw-01` 10.10.5.10 (SNAT) | SSH (key auth only) | 1 | ADR-024 | `ssh` service (the only one in `public`) |
| ICMP | ICMP | tailnet (laptop) → Splunk VMs; source `gw-01` (SNAT) | ping/traceroute for troubleshooting | 1 | ADR-024 | allowed: target `default` "implicitly allows ICMP" (firewalld zone options, verified 2026-11-27); laptop (WSL) ping to `splk-sa-01` with firewalld running: replies, `ttl=62` (2026-11-27) |
| 8000 | TCP | tailnet → search heads, MC (and standalone); NSGs see source `gw-01` 10.10.5.10 (SNAT) | Splunk Web (HTTP for now, HTTPS next: ADR-046) | 2 | web.conf 10.6.1; `ss -tlnp` on `splk-sa-01` 2026-11-27 (`0.0.0.0:8000`) | `splunk-web` service (ADR-045) |
| 8089 | TCP | SH → peers; CM ↔ peers/SHs; DS ← clients; MC → all; LM ← peers | splunkd management/REST | 2–5 | TODO (phase 3) | TODO (phase 3) |
| 9997 | TCP | UFs/HF → indexers | S2S forwarding (convention) | 2–3 | TODO (phase 2) | TODO (phase 2) |
| 9887 | TCP | peer ↔ peer | Indexer cluster replication (configurable) | 4 | TODO (phase 4) | TODO (phase 4) |
| TBD | TCP | SHC member ↔ member | SHC replication (choose in Phase 5) | 5 | TODO (phase 5) | TODO (phase 5) |
| 8088 | TCP | sources → HF or indexers | HEC (location TBD) | 2–3 | TODO (phase 2) | TODO (phase 2) |
| 8191 (+ local KV store ports) | TCP | SHC members ↔ members | KV store. 10.6 uses PostgreSQL; the `[kvstore] port` default is still 8191 and newer KV store versions also use 5432–5435, 6432, 8008, 2379, 2380. Which ones must be reachable between nodes is **unverified**. Observed on the 10.6.2.5 standalone (2026-11-27): **nothing on 8191**; `kvstore-status` says `port` is deprecated and the KV store runs as `kvstore-pdl` on 127.0.0.1 (random port); postgres on **0.0.0.0:5432**; pgbouncer 6432, traefik 5433/5434, splunk-postgres 5435 on 127.0.0.1; no 8008/2379/2380 | 2/5 | TODO (phase 5) | TODO (phase 5); 5432 stays closed (not in any service) |
| 514 or high port | TCP preferred / UDP | appliances → syslog server on HF | Syslog (Splunk 10.6: use a syslog server; TCP where possible) | 3 | TODO (phase 3) | TODO (phase 3) |
| 443 out, 3478/UDP out, 41641/UDP in | | `gw-01` ↔ internet | Tailscale control plane, DERP, STUN; 41641 in for direct connections | 1 | Tailscale KB 1082, ADR-024 | n/a (`gw-01` has no firewalld) |

Remember the **host firewall** too: the RESF Azure image doesn't ship firewalld, so every Splunk node gets it, with
the `public` zone trimmed to `ssh` (ADR-044). Open each Splunk port in firewalld **and** in the NSG. In firewalld,
each Splunk port is a named service from `splunk/install/firewalld/` (ADR-045).

What a 10.6.2.5 standalone really listens on (`ss -tlnp`, 2026-11-27): full table in
[`splunk-install-rocky.md`](../runbooks/splunk-install-rocky.md) section 3.5. On all interfaces besides 8000/8089:
**postgres 5432** (10.x storage sidecar) and **rpcbind 111** (Rocky image, socket-activated, not Splunk). Both are
blocked by firewalld and the NSG. TODO (phase 5): can the sidecar bind to localhost, or must SHC members reach 5432?
TODO (phase 6): disable `rpcbind` (no NFS in the lab).

## NSG rule matrix
Decided in [ADR-024](../decisions.md#adr-024-nsg-baseline-and-gw-01-inbound-access). Design rules:
- One NSG per subnet (`nsg-<tier>`), associated with the **subnet only**. No NIC NSGs: in the VM wizard set
  *NIC network security group* to **None** (Microsoft advises against NSGs on both levels).
- Explicit **allow** rules for the flows above, then `Deny-VNet-Inbound` (`VirtualNetwork` → `VirtualNetwork`) at
  **4000**, which is evaluated before the default **AllowVNetInBound (65000)**. Without it, the default rule allows
  everything inside the VNet.
- The deny also blocks traffic **between VMs in the same subnet** (the same evaluation order applies). Flows inside a
  subnet (e.g. `idx` ↔ `idx` replication in Phase 4) need their own allow.
- Priority bands: **100–199** admin access from `gw-01` · **200–3999** Splunk flows, added per phase in steps of 10 ·
  **4000** deny.
- Tailscale SNAT: laptop → Splunk node arrives from **10.10.5.10**, so admin rules use that source. SNAT stays on
  ([ADR-028](../decisions.md#adr-028-tailscale-subnet-router-keeps-snat-on-revisit-in-phase-3)); if it is ever turned
  off (Phase 3 revisit), these rules must change.
- NSGs are stateful (replies to an allowed flow pass). Inbound rules see traffic **after** a public IP is translated to
  the private IP, so the `nsg-access` rule targets 10.10.5.10, not the public IP.
- Outbound: Azure defaults only, no custom rules (revisit in Phase 6 hardening).
- Default rules for reference:
  - Inbound: AllowVNetInBound 65000, AllowAzureLoadBalancerInBound 65001, DenyAllInbound 65500.
  - Outbound: AllowVnetOutBound 65000, AllowInternetOutBound 65001, DenyAllOutBound 65500.
- The `VirtualNetwork` service tag also covers peered/connected ranges, the host virtual IP and **UDR prefixes**
  (and *"might also contain default routes"*). A UDR for 100.64.0.0/10 would make tailnet traffic count as "VirtualNetwork".
- Platform IPs 168.63.129.16 and 169.254.169.254 (DHCP, DNS, IMDS, health) aren't subject to NSG rules by default.
- **Expected portal warnings (⚠) on `Deny-VNet-Inbound`:** (1) *"denies traffic from AzureLoadBalancer"*: only load
  balancer health probes are subject to NSGs, and the lab has no load balancer; the VM agent/Run Command, DNS, DHCP
  and IMDS are not affected. If a load balancer is ever added, add `Allow-AzureLB-Inbound` (source `AzureLoadBalancer`)
  at 3990. (2) *"denies virtual network access"*: that is the purpose of the rule. Kept as is (decided 2026-11-21).
  Source: <https://learn.microsoft.com/en-us/azure/virtual-network/what-is-ip-address-168-63-129-16> (verified 2026-11-21).

| NSG | Priority | Direction | Source | Destination | Port | Action | Name | Phase |
|---|---|---|---|---|---|---|---|---|
| `nsg-access` | 100 | Inbound | `Internet` (service tag) | 10.10.5.10 | UDP 41641 | Allow | `Allow-Tailscale-Direct-In` | 1 |
| `nsg-access` | 4000 | Inbound | VirtualNetwork | VirtualNetwork | Any | Deny | `Deny-VNet-Inbound` | 1 |
| `nsg-mgmt`, `nsg-idx`, `nsg-search`, `nsg-ingest` | 100 | Inbound | 10.10.5.10 | own subnet CIDR | TCP 22 | Allow | `Allow-SSH-From-Gw` | 1 |
| (same four) | 110 | Inbound | 10.10.5.10 | own subnet CIDR | ICMP | Allow | `Allow-ICMP-From-Gw` | 1 |
| `nsg-search` | 120 | Inbound | 10.10.5.10 | 10.10.3.0/24 | TCP 8000 | Allow | `Allow-SplunkWeb-From-Gw` (build log entry 11) | 2 |
| (same four) | 4000 | Inbound | VirtualNetwork | VirtualNetwork | Any | Deny | `Deny-VNet-Inbound` | 1 |
| (same four) | 200–3999 | Inbound | per flow | per flow | per flow | Allow | per flow | TODO (phase 2–5): add from the ports table as each flow is built |
| `nsg-endpoints` | | | | | | | | TODO (optional): only if `snet-endpoints` is created |

Own subnet CIDR: `nsg-mgmt` 10.10.1.0/24 · `nsg-idx` 10.10.2.0/24 · `nsg-search` 10.10.3.0/24 · `nsg-ingest` 10.10.4.0/24.

Sources (verified 2026-11-21):
- NSG overview: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview>
- How NSGs filter traffic: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works>
- Service tags: <https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview>
- Public IP addresses: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses>
- VNet FAQ (reserved IPs): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq>

## Tailscale design
- `gw-01` runs Tailscale as a **subnet router** advertising `10.10.0.0/16,168.63.129.16/32` (the /32 carries DNS
  queries to Azure DNS, ADR-029), with `--accept-dns=false` on `gw-01` itself. The routes are auto-approved by the
  tailnet policy (`autoApprovers`, ADR-032); check them under Machines › `gw-01` › Subnets.
- Tailnet policy ([ADR-032](../decisions.md#adr-032-tailnet-policy-tagged-subnet-router-least-privilege-grants-auto-approved-routes),
  [`infra/tailscale/policy.hujson`](../../infra/tailscale/policy.hujson)): `gw-01` is tagged `tag:subnet-router`.
  Grants are least privilege: Samir's own devices reach each other, `10.10.0.0/16`, Azure DNS on port 53, and
  `gw-01` on SSH. The tag has no outbound grant, and save-time `tests` assert that.
- Linux prerequisites: `net.ipv4.ip_forward = 1` (and the IPv6 equivalent) in `/etc/sysctl.d/99-tailscale.conf`;
  check firewalld masquerade (KB 1019). Azure NIC IP forwarding stays **off** while SNAT is on; enable it only if
  forwarded traffic fails (ADR-028).
- The laptop, the VMware lab hosts (or a router VM there) and the VPS join the tailnet. Splunk nodes do **not** run Tailscale (by default).
- Only outbound connectivity is required (TCP 443, UDP 3478). Inbound UDP 41641 on `gw-01` is optional and allows
  direct (non-relayed) connections, but only with a public IP on `gw-01`. **Allowed** in `nsg-access` (ADR-024).
- Bootstrap (ADR-024): Tailscale is installed with **Azure Run Command** (no inbound SSH). Run Command is
  non-interactive, so `tailscale up` uses a tagged, one-off, short-lived auth key (treat it as a secret and never put it in the repo).
  Check the VM agent status is *Ready* **before** generating the auth key. Without the agent, Run Command and every
  extension (including the portal's password/SSH-key reset, VMAccess) fail, while cloud-init still provisions the VM.
  Fallback when the agent is down: Serial Console (boot diagnostics on) + GRUB `rd.break` + `chroot /sysroot`. That
  gives a root shell with no password and no network (ISS-016,
  [`serial-console-rescue`](../../notes/azure/serial-console-rescue.md)).
  Every Rocky 9 VM needs the `60-net.rules` mask before its 2nd boot, or the agent breaks
  ([ADR-034](../decisions.md#adr-034-rocky-linux-9-on-accelerated-networking-mask-60-netrules-before-the-second-boot)).

### SNAT, DNS path and other design points
1. **SNAT: decided, keep it on; revisit in Phase 3** ([ADR-028](../decisions.md#adr-028-tailscale-subnet-router-keeps-snat-on-revisit-in-phase-3)).
   By default *"Tailscale uses source network address translation (SNAT)"*, so traffic *"appears to come from the router itself"*.
   - Harmless for SSH/Web/S2S. But syslog from remote devices would arrive at the HF with source `10.10.5.10`.
   - Phase 3 options:
     - a. keep SNAT and rely on hostnames inside syslog messages, or a UF on the source host
     - b. `--snat-subnet-routes=false` (Linux only) + an Azure route table sending 100.64.0.0/10 to `gw-01`, plus IP
       forwarding on `gw-01`'s NIC. The docs list one built-in route 100.64.0.0/10 → None; the effective routes of
       `gw-01` show 113 more specific pieces (2026-11-24). By longest prefix they could beat a /10 UDR, and the docs
       don't say whether Azure removes them. TODO (phase 3): test with effective routes before choosing this option
       ([`vnet-subnets`](../../notes/azure/vnet-subnets.md))
     - c. Tailscale on the HF itself
2. **DNS for tailnet clients: decided** ([ADR-029](../decisions.md#adr-029-dns-azure-private-dns-zone-splunklabinternal-with-autoregistration)):
   advertise 168.63.129.16/32 and set split DNS `splunklab.internal` → 168.63.129.16. Tailscale documents this path
   for `internal.cloudapp.net`, not for custom private zones, so we tested it ourselves.
   Configured 2026-11-23: Tailscale console › DNS › Nameservers › Custom `168.63.129.16`, "Restrict to domain"
   `splunklab.internal`; MagicDNS on. **Works** (tested 2026-11-24 from the laptop:
   `Resolve-DnsName gw-01.splunklab.internal` → 10.10.5.10).
3. **Single router** = single point of failure. Acceptable for a lab; a second router (HA) is not needed.

Sources:
- Subnet routers: <https://tailscale.com/kb/1019/subnets>
- Azure Linux VM guide: <https://tailscale.com/kb/1142/cloud-azure-linux>
- Azure reference architecture: <https://tailscale.com/kb/1314/azure-reference-architecture>
- Firewall ports: <https://tailscale.com/kb/1082/firewall-ports>
- Tags: <https://tailscale.com/kb/1068/tags> · Grants syntax: <https://tailscale.com/kb/1538/grants-syntax> ·
  Policy syntax (`autoApprovers`, `tests`): <https://tailscale.com/kb/1337/policy-syntax> (verified 2026-11-23)

## Outbound internet (decided: ADR-023)
VMs need outbound for `dnf`, Splunk downloads and Tailscale. **Since 2026-04-01 the portal creates new VNets with
private subnets** (no default outbound access), so an explicit method is required
([`azure-environment.md`](../azure-environment.md#default-outbound-access-phase-1-decision-input)).

Decision ([ADR-023](../decisions.md#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01)):
| Subnet | Outbound via |
|---|---|
| `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest` (+ `snet-endpoints` if used) | One **NAT gateway** `ng-splunklab-gwc`, StandardV2, with StandardV2 public IP `pip-ng-splunklab-gwc` |
| `snet-access` (`gw-01`) | `gw-01`'s own **Standard static public IP**; **no NAT gateway** on this subnet (it would override the VM's IP) |

- `nsg-access`: no inbound from the internet except UDP 41641 (ADR-024). SSH only via the tailnet.
- Don't add 0.0.0.0/0 UDRs to the Splunk subnets: a route to an appliance overrides the NAT gateway.
- SKU: **StandardV2** ([ADR-037](../decisions.md#adr-037-nat-gateway-sku-standardv2)): Microsoft's recommendation,
  supported in Germany West Central (checked 2026-11-26). Zone-redundant; NAT flow logs off.

## DNS (decided: ADR-029)
- **Azure Private DNS zone `splunklab.internal`**, linked to `vnet-splunklab-gwc` with **autoregistration**
  ([ADR-029](../decisions.md#adr-029-dns-azure-private-dns-zone-splunklabinternal-with-autoregistration)).
  - Names: `<vm-name>.splunklab.internal`, e.g. `splk-idx-01.splunklab.internal`, `gw-01.splunklab.internal`.
  - One registration zone per VNet; VMs only, primary NIC, A records only (no PTR).
  - Records are removed while a VM is deallocated and come back at start; static IPs keep addresses stable.
  - Cost: $0.50 per zone per month + $0.40 per million queries.
- Tailnet clients: split DNS `splunklab.internal` → 168.63.129.16 through `gw-01` (see Tailscale design above).
  Fallback if that fails: hosts entries on the laptop. A DNS Private Resolver (~$180/month) is out of scope.
- **No `.local`** (Microsoft: *"Not all operating systems support this domain"*; it is used by mDNS).
- Docs: <https://learn.microsoft.com/en-us/azure/dns/private-dns-autoregistration> (verified 2026-11-22)
