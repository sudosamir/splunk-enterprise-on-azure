# Azure environment

Facts about the Azure subscription this lab runs in: what the policies allow, how quota and billing behave, and
gotchas. **No subscription IDs, tenant IDs or tenant domain names in this file.**
Facts checked 2026-11-20/21 in the portal/CLI (by Samir) and against Microsoft Learn (2026-11-21).

## Subscription
- Name: **"Samir"**. Role: **Owner**, with a condition that blocks assigning certain roles.
- Provided by the academy, under an academy **management group** ("Academic" / "Students") that assigns policies.
  The subscription administrator approved using it for this lab ([ADR-003](decisions.md#adr-003-subscription-academy-sponsored-subscription)).
- Region for everything: **Germany West Central** (`germanywestcentral`). Germany North is not available to this subscription.

## Policies that affect us (inherited from the management group)
| Policy | Effect on the lab |
|---|---|
| *Allowed virtual machine size SKUs*: `standard_b1s, standard_b1ms, standard_b2s, standard_b2ms, standard_d2s_v3, standard_b1ls, standard_d2s_v5, standard_d2as_v5, standard_d2s_v6, standard_d2s_v7` | Max **2 vCPU / 8 GB** per VM. D2s_v5 and D2as_v5 are allowed but their families have 0 quota, so they are unusable. |
| *Block Premium Disks* + *Academic: Auto-convert Premium disks to Standard SSD* | **Standard SSD only** (OS and data disks). |
| *Configure VM OS disk to delete automatically with VM* | Deleting a VM deletes its OS disk. **Data disks are separate**: delete them explicitly or delete the RG. |
| *Add created-on tag to all resources* | A `created-on` tag appears automatically; don't fight it. |
| *Deny VPN Gateway – Students MG* | No site-to-site/point-to-site VPN Gateway, hence Tailscale ([ADR-012](decisions.md#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes)). |
| *Deny enabling Defender paid plans / Defender CSPM paid plan* | Free Defender tier only. |
| *Deny Azure DDoS Protection plans* | n/a for a lab. |
| *ASC Default* initiative | Audit/compliance only (recommendations, no deny). |
| *Require a tag on resources (tag: owner)* | Assigned to **another subscription's RG**, so it does **not** apply here. We tag everything anyway. |

Where to see them: **Portal › Policy › Assignments** (inherited management-group assignments are listed there;
see ISS-002 for the CLI flag that didn't work).

## Quota
| Quota | Limit | Notes |
|---|---|---|
| Total Regional vCPUs | **33** | Raised from 10 on 2026-11-21 (self-submitted after admin OK) |
| VM-family vCPUs (Dsv6, Dsv7, BS, DSv3, …) | **10 each** | Each family is capped separately |
| DSv5, DASv5 families | 0 | Hence D2s_v5 / D2as_v5 are unusable |

- **Deallocated VMs still count.** Microsoft Learn: *"Quota is calculated based on the total number of cores in use
  both allocated and deallocated."* (ISS-004). Quota itself costs nothing.
- Having quota doesn't guarantee capacity in the region.
- Phase-by-phase budget: [`architecture/sizing.md`](architecture/sizing.md).
- Source: <https://learn.microsoft.com/en-us/azure/virtual-machines/quotas>

## Billing behavior
- **Deallocated** VM: compute not billed. **Disks and networking keep billing** while they exist.
- **"Stopped (allocated)"**, the state after an OS shutdown from inside the VM, **is still billed**. Always
  `az vm deallocate` (or the portal *Stop* button, which deallocates).
- **Standard public IPs** are static and billed per hour while they exist, attached or not. Basic SKU was retired 2025-09-30.
- **VPN Gateway** has an hourly compute cost while provisioned (denied by policy anyway).
- Sources:
  - <https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing>
  - <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses>
  - <https://azure.microsoft.com/en-us/pricing/details/ip-addresses/>
  - <https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways>

## VM size lifecycle warning: B-series v1
- Microsoft lists **B-series v1 (B1ls, B1s, B1ms, B2s, B2ms) as End of Life**: announced 2025-10-15, **retiring 2028-11-15**.
- Since July 2026 **capacity restrictions** apply: *"New subscriptions can't deploy the affected VM series"*, and
  existing subscriptions get no additional quota.
- This policy's allowed list contains **only v1 B sizes** (no Bsv2).
- **Confirmed 2026-11-22: this subscription can't deploy B-series v1.** `az vm list-skus --all` shows every B v1
  size as `NotAvailableForSubscription` although the BS quota is 10 ([ISS-012](issues.md#iss-012-b-series-v1-sizes-notavailableforsubscription-despite-bs-quota-10)).
- **Dsv3 is End of Life too** (retires 2029-11-15) and capacity-restricted since July 2026, so it isn't a safe fallback.
  Decision: current generation only (D2s_v6 / D2s_v7), see [ADR-026](decisions.md#adr-026-vm-sizes-current-generation-only).
- Sources:
  - <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bv1-series>
  - <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions>

## Default outbound access (Phase 1 decision input)
- Microsoft Learn (page dated 2026-07-24): *"For the API version released after March 31, 2026, subnets in new virtual
  networks have `defaultOutboundAccess` set to `false` by default."* Existing VNets are unchanged.
- A Microsoft Tech Community post (2026-04-22) names API version `2025-07-01` and says **the portal has used the new
  model since 2026-04-01**. A VNet built in the portal now has **private subnets**, so VMs have **no internet
  access** until we add an explicit method.
- Documented explicit methods: **NAT gateway** (Microsoft's recommendation), Standard load balancer outbound rules,
  **Standard public IP on the NIC**, firewall/NVA via a UDR.
- Gotchas:
  - Changing a subnet's private setting takes effect only after its VMs are deallocated.
  - UDRs with next hop `Internet` break in private subnets.
  - In IaC, set `defaultOutboundAccess` explicitly.
- Tailscale interaction: Tailscale's Azure reference architecture says a NAT gateway *"is a Hard NAT and will prevent
  direct connections"*, so traffic falls back to DERP relays. That works, but it's slower.
- Sources:
  - <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access>
  - <https://techcommunity.microsoft.com/t5/azure-networking-blog/private-subnets-by-default-in-azure-virtual-networks-what/ba-p/4513778>
  - <https://tailscale.com/kb/1314/azure-reference-architecture>
- **Decided:** [ADR-023](decisions.md#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01)
  (NAT gateway for the Splunk subnets, public IP on `gw-01`). Summary in [`architecture/network.md`](architecture/network.md#outbound-internet-decided-adr-023).

## Cost Management and budgets
- **Supported on this subscription:** the overview shows *Plan: Azure Plan* and real cost data (checked 2026-11-21).
  Microsoft Learn: *"Classic Cloud Solution Provider (CSP) and sponsorship subscriptions aren't supported in Cost Management"*
  (Azure for Students isn't either), so check the plan/offer before relying on budgets.
- A budget **only alerts**: *"Resources aren't affected, and your consumption isn't stopped."* Up to five thresholds
  and five email addresses; *actual* or *forecasted* cost.
- **Delay:** cost data is *"typically available within 8-24 hours and budgets are evaluated against these costs every
  24 hours"*. An alert can arrive a day or more after the spend: a safety net, not a kill switch.
- Budgets are free. Cost data doesn't factor in credits.
- **Portal gotcha:** the global Cost Management page may open at a management group scope (*Tenant Root Group*).
  Open it from Subscriptions › Samir › Cost Management instead.
- Our budget: see [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) entry 1.
- Sources (verified 2026-11-21):
  - <https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets>
  - <https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/understand-cost-mgt-data>
  - <https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/overview-cost-management>
  - <https://azure.microsoft.com/en-us/pricing/details/cost-management/>

## Auto-shutdown
- The per-VM **auto-shutdown** schedule exists (default time zone UTC; set it to local time).
- The doc doesn't state whether it **deallocates**. **In our lab it does** (`gw-01`, 2026-11-25, about 2 minutes after the
  set time, after a graceful guest shutdown: ISS-017).
- It stays the safety net; the routine is `scripts/lab-stop.sh` (ADR-027).
- Source: <https://learn.microsoft.com/en-us/azure/virtual-machines/auto-shutdown-vm>

## Clean slate (2026-11-21)
- All previous resource groups were deleted; usage **0 of 33** vCPUs.
- An empty `NetworkWatcherRG` may exist. Azure recreates it automatically when a VNet is created, so leave it.

## Gotchas
- **Portal Subscription filter:**
  - The portal often defaults filters to *another* subscription the account can see. Always check the filter says **Samir** (ISS-001, ISS-007).
  - In the CLI, always pass `--subscription "Samir"`; it is the reliable check.
- **Marketplace image search:** `az vm image list --all` scans the whole catalog and hangs (ISS-003); narrow by publisher.
- **az CLI flags** differ between versions. Check `--help` first (ISS-002).
