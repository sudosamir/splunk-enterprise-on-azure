# NAT gateway: Standard vs StandardV2, build and verify

> Verified on: Azure (Germany West Central), 2026-11-26 · Status: Draft

## What it is
A managed **outbound-only** SNAT service attached to subnets. VMs in those subnets reach the internet from the
gateway's public IP; nothing on the internet can open a connection in (only replies to the VM's own connections).
Basics, precedence and private subnets: [`outbound-and-private-subnets.md`](outbound-and-private-subnets.md).

## Why it matters
- Our Splunk subnets are private: without it, no `dnf`, no Splunk download (ADR-023).
- It bills **24/7 from creation**, VMs running or not. Delete it for long breaks.

## Standard vs StandardV2 (ADR-037)
| | Standard | **StandardV2** (ours) |
|---|---|---|
| Zones | zonal or no zone | **zone-redundant only** (no zone field in the portal) |
| Public IP | Standard IPs | **StandardV2 IPs only** (and V2 IPs work only with V2 resources) |
| Price | $0.045/h + $0.045/GB | **same** ("no cost difference between the two SKUs") |
| Upgrade | – | **no in-place upgrade** from Standard: recreate |
| Status | GA | **GA** (Azure Update 547772, "Launched", 2026-01) |
- StandardV2 IP price: **not published** on 2026-11-26 (no Retail Prices API meter, empty pricing column). Read the real
  charge in Cost analysis.
- TCP idle timeout 4 min default (4–120); UDP fixed at 4. Flow logs $4/month (we keep them off). NAT64 field: Disabled.

## How (portal, as built 2026-11-26, build log entry 8)
1. **Public IP first:** Public IP addresses › + Create › SKU **Standard V2**, Tier Regional, (zone-redundant), Static.
2. NAT gateways › + Create › Basics: SKU **Standard V2** › Outbound IP: pick the existing V2 IP › **Networking**: VNet +
   tick the subnets › Tags › Review + create.
3. Ours: `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. **Not `snet-access`**: a NAT gateway takes over
   outbound even for a VM with its own public IP, which would change `gw-01`'s Tailscale source address.

## Gotchas
- `zones: null` on the V2 gateway in the API; the V2 IP shows `zones: 1, 2, 3` (= zone-redundant).
- A `0.0.0.0/0` UDR to an appliance overrides the NAT gateway. Don't add one to the Splunk subnets.
- Alternative we rejected: `gw-01` as a home-made NAT (UDR + NIC IP forwarding + masquerade). Cheaper, but all Splunk
  egress would depend on one VM we restart and auto-shut down (ADR-023 option B).

## Verify / troubleshoot
```bash
# laptop (WSL), read-only: gateway, its IP (name only), subnet associations (no IDs printed)
az network nat gateway show -g rg-splunklab-gwc -n ng-splunklab-gwc --subscription "Samir" \
  --query "{sku:sku.name, idle:idleTimeoutInMinutes, state:provisioningState, tags:tags}" -o json
az network nat gateway show -g rg-splunklab-gwc -n ng-splunklab-gwc --subscription "Samir" \
  --query "publicIpAddresses[].id" -o tsv | xargs -n1 basename
az network vnet subnet list -g rg-splunklab-gwc --vnet-name vnet-splunklab-gwc --subscription "Samir" \
  --query "[].{name:name, natGw:natGateway!=null, defaultOutbound:defaultOutboundAccess}" -o table
```
```bash
# on a VM in a NAT subnet: outbound works? (prints a status line only, never the NAT IP)
curl -sI https://dl.rockylinux.org/pub/rocky/ | head -1      # HTTP/2 200
```

## Official docs
- NAT gateway SKUs: <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-sku>
- NAT gateway FAQ: <https://learn.microsoft.com/en-us/azure/nat-gateway/faq>
- Quickstart, StandardV2: <https://learn.microsoft.com/en-us/azure/nat-gateway/quickstart-create-nat-gateway-v2>
- Pricing: <https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/>

## Related
- [`outbound-and-private-subnets.md`](outbound-and-private-subnets.md), ADR-023, ADR-037, build log entry 8
