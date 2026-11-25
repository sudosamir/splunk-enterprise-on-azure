# Azure VNets, subnets and routes

> Verified on: Azure (Germany West Central), 2026-11-24 · Status: Reviewed

## What it is
- **VNet:** a private network in one region with its own address space (ours: `vnet-splunklab-gwc`, 10.10.0.0/16).
- **Subnet:** a slice of it. Azure reserves 5 addresses in each (.0–.3 and the last), so the first usable host is `.4`.
- **System routes:** Azure gives every subnet a route table we never created.

## Why it matters
- **Routing and filtering are separate.** Azure routes between all subnets by default; only NSGs stop traffic
  ([`nsg.md`](nsg.md)). A subnet alone isolates nothing.
- A packet can be allowed by the NSG and still be dropped by a route, with the same symptom: a timeout.

## How
**Route selection**
1. The **longest matching prefix** wins.
2. Equal prefixes: user-defined (UDR), then BGP, then system. (VNet, peering and service-endpoint system routes are
   preferred even over more specific BGP routes.)

**`gw-01`'s effective routes** (135, all *Default*, no route table; 2026-11-24)
| Prefix | Next hop | Meaning |
|---|---|---|
| `10.10.0.0/16` | VnetLocal (docs: *Virtual network*) | All our subnets reach each other, before NSGs |
| `0.0.0.0/0` | Internet | Listed although the subnet is private: a route alone isn't internet access |
| `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16` | None = **dropped** | Our /16 is more specific than `10.0.0.0/8`, so it wins |
| 113 pieces of `100.64.0.0/10` | None = **dropped** | Why a reply to a tailnet address fails without SNAT (ADR-028) |

```bash
# laptop (WSL), read-only; the VM must be running
az network nic show-effective-route-table -g rg-splunklab-gwc -n gw-01297 --subscription "Samir" -o table

# laptop (WSL), read-only: prefix, private-subnet setting, NSG, route table and NAT gateway per subnet
az network vnet subnet list -g rg-splunklab-gwc --vnet-name vnet-splunklab-gwc --subscription "Samir" \
  --query "[].{name:name, prefix:addressPrefix || addressPrefixes[0], defaultOutbound:defaultOutboundAccess, nsg:networkSecurityGroup.id && 'set', routeTable:routeTable.id && 'set', natGw:natGateway.id && 'set'}" -o table
```

## Gotchas
- **Docs vs reality:** the docs list one `100.64.0.0/10` → None route. Azure showed 113 pieces covering 99.8 % of it, with
  32 small gaps between 100.88.3.0 and 100.91.46.63. Not documented.
- **A UDR for `100.64.0.0/10` may lose** to those pieces (`/11`, `/12`, …) by longest prefix. The docs don't say whether
  Azure removes them when the UDR is added. TODO (phase 3): test before relying on it.
- The overview page says all resources have outbound internet by default. **Not in private subnets** (ADR-023).
- **IP forwarding** (NIC setting) is needed on a VM that forwards packets with a source that isn't its own. Ours is off:
  SNAT makes the packets `gw-01`'s own.
- `-o table` with `natGw`/`routeTable` null in every row hides those columns: no column means nothing is attached.
- Subnets can't be tagged; the VNet's tags don't cover them.

## Verify / troubleshoot
- VM unreachable? In order: effective routes (is the next hop *None*?), then the NSG
  (`az network nic list-effective-nsg`), then firewalld on the VM.
- Network Watcher › **Next hop** answers "where does this packet go" for one destination (not used yet).

## Official docs
- VNet overview: <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-overview>
- Traffic routing (system routes, UDRs): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview>
- Diagnose a routing problem: <https://learn.microsoft.com/en-us/azure/virtual-network/diagnose-network-routing-problem>
- NIC settings (IP forwarding): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-network-interface>
- VNet FAQ (reserved addresses, verified 2026-11-21): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq>
- (the others read 2026-11-24)

## Related
- ADR-011, ADR-022, ADR-023, ADR-028 · [`network.md`](../../docs/architecture/network.md) · build log entry 3
- [`nsg.md`](nsg.md), [`outbound-and-private-subnets.md`](outbound-and-private-subnets.md),
  [`../linux/tailscale-subnet-router.md`](../linux/tailscale-subnet-router.md)
- SPLK-1003: none (Azure foundations)
