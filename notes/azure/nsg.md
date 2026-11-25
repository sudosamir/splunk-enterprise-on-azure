# Azure network security groups (NSGs)

> Verified on: Azure (Germany West Central), az CLI 2.86.0, 2026-11-21 · Status: Reviewed

## What it is
A **stateful** layer 3/4 filter (source, source port, destination, destination port, protocol) attached to a subnet
or a NIC. Rules allow or deny; Azure evaluates them by **priority** (100–4096, lowest number first) and stops at the
first match.

## Why it matters
- It is the only filter between our subnets. Without an explicit deny, the default rules let every VM reach every VM.
- A missing allow or a wrong source IP is a silent drop: the symptom is a **timeout**, not "connection refused".

## How (our lab, ADR-024)
| NSG | Pri | Source → Destination | Port | Action |
|---|---|---|---|---|
| `nsg-access` | 100 | `Internet` → 10.10.5.10 | UDP 41641 | Allow (Tailscale direct) |
| `nsg-mgmt` / `-idx` / `-search` / `-ingest` | 100 | 10.10.5.10 → own /24 | TCP 22 | Allow |
| (same four) | 110 | 10.10.5.10 → own /24 | ICMP | Allow |
| all five | 4000 | `VirtualNetwork` → `VirtualNetwork` | Any | **Deny** (overrides 65000) |

- Priority bands: **100–199** admin from `gw-01` · **200–3999** Splunk flows, added per phase · **4000** deny.
- Outbound: Azure defaults only. Subnet-level NSGs only (VM wizard: *NIC network security group* = None).
- Default rules (can't be deleted, only overridden):

| Direction | 65000 | 65001 | 65500 |
|---|---|---|---|
| Inbound | AllowVnetInBound | AllowAzureLoadBalancerInBound | DenyAllInbound |
| Outbound | AllowVnetOutBound | AllowInternetOutBound | DenyAllOutBound |

```bash
# laptop (WSL): one baseline NSG + 3 rules + subnet association (MUTATING, asks y/N)
infra/azure/cli/nsg-baseline-create.sh search 10.10.3.0/24

# laptop (WSL): add a Splunk flow later (MUTATING), as an inbound rule on the LISTENING side's NSG
az network nsg rule create --subscription "Samir" -g rg-splunklab-gwc --nsg-name <nsg> \
  -n <Allow-Name> --priority <200-3999> --direction Inbound --access Allow --protocol Tcp \
  --source-address-prefixes <source-ip-or-cidr> --source-port-ranges '*' \
  --destination-address-prefixes <own-subnet-cidr> --destination-port-ranges <port> \
  --description "<why> (ADR-0XX)"
```

## Gotchas
- **No NSG ≠ default rules.** No NSG means no rules: nothing is filtered inside the VNet. A new NSG with only the
  default rules **still allows** all VNet traffic (65000 matches before 65500). Exception: a **Standard public IP** is
  closed to inbound traffic until an NSG allows it.
- **Stateful:** replies to an allowed flow pass automatically. Write one inbound rule on the NSG of the side that
  **listens**; never add "reply" rules. Rule changes only affect new connections.
- **Order:** inbound = subnet NSG, then NIC NSG; outbound = NIC, then subnet. Both must allow. The same order applies
  to traffic **within** a subnet, so our Deny at 4000 also blocks VM ↔ VM in one subnet (Phase 4 replication needs an allow).
- **Public IP:** the NSG sees inbound traffic **after** public → private translation. Rules target 10.10.5.10, not the public IP.
- **Tailscale:** the NSG only sees the outer packets (WireGuard UDP, or DERP over TCP 443 that `gw-01` opened).
  SSH to `gw-01` over the tailnet needs **no** TCP 22 rule.
- **SNAT:** laptop → Splunk VM through `gw-01` arrives from **10.10.5.10**, not from your 100.x address. If SNAT is
  turned off, the admin rules change (source 100.64.0.0/10, plus a UDR).
- **Service tags:** `VirtualNetwork` = VNet space + peered/connected ranges + host virtual IP + **UDR prefixes** (it
  "might also contain default routes"); a UDR for 100.64.0.0/10 would make tailnet traffic count as VirtualNetwork.
  Use `Internet`, not `Any`, for internet-facing allows, so VNet hosts don't match them.
- **Platform IPs** 168.63.129.16 / 169.254.169.254 (VM agent and Run Command, DNS, DHCP, IMDS) are not subject to NSGs
  by default. Only load balancer health probes are, so the portal's two ⚠ warnings on `Deny-VNet-Inbound` are expected.
- Each priority must be unique per direction; leave gaps (steps of 10).
- The portal offers ICMPv4/ICMPv6 and stores `TCP`/`ICMP`; the CLI uses `Icmp` and stores `Tcp`/`Icmp`. Same effect.

## Verify / troubleshoot
```bash
# laptop (WSL): rules, tags and subnet associations of all lab NSGs (read-only)
infra/azure/cli/nsg-verify.sh

# laptop (WSL): one NSG including the default rules (read-only)
az network nsg rule list -g rg-splunklab-gwc --nsg-name nsg-idx --subscription "Samir" --include-default -o table

# laptop (WSL), once a VM exists: effective rules on its NIC (read-only)
az network nic list-effective-nsg -g rg-splunklab-gwc -n <nic-name> --subscription "Samir"
```
- Network Watcher › **IP flow verify**: which rule allows or denies a given 5-tuple to a VM (Phase 2+).
- Remember firewalld on the VM: an NSG allow doesn't help if the host firewall drops the port.

## Official docs
- NSG overview: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview>
- How NSGs filter traffic: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works>
- Service tags: <https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview>
- Public IP addresses: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses>
- What is 168.63.129.16: <https://learn.microsoft.com/en-us/azure/virtual-network/what-is-ip-address-168-63-129-16>
- IP flow verify: <https://learn.microsoft.com/en-us/azure/network-watcher/ip-flow-verify-overview> (URL to verify)

## Related
- [ADR-024](../../docs/decisions.md#adr-024-nsg-baseline-and-gw-01-inbound-access), ADR-011, ADR-012, ADR-023
- [`network.md` NSG rule matrix](../../docs/architecture/network.md#nsg-rule-matrix), build log entry 4
- [`outbound-and-private-subnets.md`](outbound-and-private-subnets.md)
- SPLK-1003: not on the blueprint (Azure infrastructure). The Splunk ports these rules will open come in Phase 2+.
