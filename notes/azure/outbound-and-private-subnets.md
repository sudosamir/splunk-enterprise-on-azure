# Outbound access and private subnets

> Verified on: Azure (Germany West Central), 2026-11-21 · Status: Draft

## What it is
- **In** (you → VM: SSH, Splunk Web) and **out** (VM → internet: `dnf`, downloads, Tailscale) are separate problems.
  In = Tailscale via `gw-01` (ADR-012). Out = this card.
- **Default outbound access** (old behavior): a VM with no explicit method still reached the internet through an
  implicit, Microsoft-owned public IP that could change.
- **Private subnet** (new default: portal since 2026-04-01, API versions after 2026-03-31): `defaultOutboundAccess = false`.
  **No internet at all** until you add an explicit method.

## Why it matters
- A VM in a private subnet can't `dnf`, download Splunk or reach Tailscale. If `gw-01` has no outbound, there is no lab access.
- The method you pick decides the cost and whether Tailscale connects directly or through relays.

## How
Explicit methods: **NAT gateway** (Microsoft's recommendation) · **public IP on the NIC** · LB outbound rules ·
NVA/firewall behind a UDR `0.0.0.0/0`.

Our lab ([ADR-023](../../docs/decisions.md#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01)):
| Subnet | Outbound via |
|---|---|
| `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest` | NAT gateway `ng-splunklab-gwc` + `pip-ng-splunklab-gwc` (created in Phase 2, before the first Splunk VM) |
| `snet-access` (`gw-01`) | `gw-01`'s own Standard static public IP `pip-gw-01`; **no** NAT gateway on this subnet |

Portal: Virtual network › Address space › Add a subnet › **Enable private subnet (no default outbound access)** (checked by default).

```bash
# laptop (WSL), read-only: private-subnet setting per subnet (expect False)
az network vnet subnet list -g rg-splunklab-gwc --vnet-name vnet-splunklab-gwc --subscription "Samir" \
  --query "[].{name:name, prefix:addressPrefix || addressPrefixes[0], defaultOutbound:defaultOutboundAccess}" -o table
```

## Gotchas
- **Precedence:** a UDR `0.0.0.0/0` to an appliance beats a NAT gateway; a NAT gateway beats a VM's own public IP.
  That's why `snet-access` must stay without a NAT gateway.
- A **public IP on a VM ≠ exposed**: the NSG decides what may come in.
- Changing a subnet's private setting only reaches existing VMs after a stop/deallocate.
- UDRs with next hop `Internet` break in private subnets.
- A NAT gateway is a **hard NAT**: Tailscale falls back to DERP relays. Subnet routers want their own public IP.
- Cost (2026-11-21): NAT gateway $0.045/h + $0.045/GB + its public IP; Standard static public IP $0.005/h.
  Both bill **while they exist**, even with every VM deallocated.
- IaC (Phase 6): set the default-outbound setting explicitly; don't rely on API-version defaults.

## Verify / troubleshoot
```bash
# on a VM: which public IP do I leave from? (gw-01's own IP vs the NAT gateway's IP)
curl -s https://ifconfig.me    # TODO (phase 1): confirm on gw-01 once it exists
```
- No internet on a VM? Check: is the subnet private, is a NAT gateway attached, or does the NIC have a public IP?
  Does the NSG allow outbound? Does a UDR override the route?

## Official docs
- Default outbound access: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access>
- NAT gateway overview: <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview>
- VNet traffic routing (UDRs): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview>
- Tailscale Azure reference architecture: <https://tailscale.com/docs/reference/reference-architectures/azure>

## Related
- [`cost-and-budgets.md`](cost-and-budgets.md), [`docs/architecture/network.md`](../../docs/architecture/network.md)
- ADR-012, ADR-023 · SPLK-1003: none (Azure foundations)
