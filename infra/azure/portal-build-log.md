# Azure portal build log

Every setting chosen in the Azure portal, step by step, in the order we built it. This is the **spec for the
Terraform rebuild** in Phase 6 ([ADR-010](../../docs/decisions.md#adr-010-infrastructure-method-portal-first-then-terraform)),
so record *all* non-default choices and the defaults we consciously accepted.

Rules:
- Before each step, check that the Subscription filter shows **Samir**.
- No IDs, no public IPs (write `<redacted>`).
- Note which blade and tab each setting is on, so it can be found again.

## Entry format
```
### <n>. <Resource>: <name>
- Date: YYYY-MM-DD · Phase: N · Related ADR: ADR-0XX
- Blade / path: Portal › ... › Create
| Tab | Setting | Value | Why / default? |
|---|---|---|---|
- Verification: <az ... show --subscription "Samir" ... output summary>
- Terraform resource: azurerm_<type> (TODO (phase 6))
```

## Log
Planned order:
1. ~~Budget + alert (Cost Management): check access first~~ done, see entry 1
2. ~~Resource group `rg-splunklab-gwc` (ADR-022)~~ done, see entry 2
3. ~~VNet `vnet-splunklab-gwc` + subnets (note the *private subnet* / default outbound setting)~~ done, see entry 3
4. ~~NSGs per subnet + rules + subnet associations~~ done, see entry 4
5. Private DNS zone `splunklab.internal` + VNet link with autoregistration (ADR-029), just before `gw-01` so it
   registers itself
6. `gw-01`: image `resf:rockylinux-x86_64:9-base` (Gen2, ADR-025; record the exact version; Marketplace terms
   accepted at Create), size **D2s_v6** (ADR-026), NIC/static IP 10.10.5.10, NIC NSG None, public IP `pip-gw-01`
   (ADR-023), tags, auto-shutdown with notification (ADR-027)
7. NAT gateway `ng-splunklab-gwc` + `pip-ng-splunklab-gwc` on the Splunk subnets (ADR-023): just before the first
   Splunk VM (Phase 2), because it bills 24/7 from creation

### 1. Budget: budget-splunklab-monthly
- Date: 2026-11-21 · Phase: 1 · Related ADR: ADR-023 (fixed costs the budget must cover)
- Blade / path: Portal › Subscriptions › Samir › Cost Management › Budgets › + Add
  (start from the subscription: the global Cost Management page opened at the *Tenant Root Group* management group scope)

| Tab | Setting | Value | Why / default? |
|---|---|---|---|
| Create a budget | Scope | Subscription **Samir**, no filter | Catches forgotten resources in any RG, not only `rg-splunklab-gwc` |
| Create a budget | Name | `budget-splunklab-monthly` | Readable |
| Create a budget | Reset period | Monthly | Default; matches the bill |
| Create a budget | Creation date | 2026-11-01 | Set by the portal (first of the current month) |
| Create a budget | Expiration date | 2028-10-31 | Default (~2 years). **After this date alerts stop silently**: extend before then |
| Create a budget | Amount | €50 | Phase 1 is a few €/month; Phase 2 adds the NAT gateway (~€30/month). Raise in Phase 3+. Portal suggested €20 (based on old spend) |
| Set alerts | Alert 1 | Actual cost, 50 % (€25) | Early warning |
| Set alerts | Alert 2 | Actual cost, 80 % (€40) | |
| Set alerts | Alert 3 | Actual cost, 100 % (€50) | |
| Set alerts | Alert 4 | Forecasted cost, 100 % (€50) | Warns *before* the money is spent |
| Set alerts | Action group | None | Email only, no automation |
| Set alerts | Recipient | Samir's personal email (`<redacted>`) | The academy account may have no mailbox |

- Verification: budget listed under Subscriptions › Samir › Budgets (Monthly, €50.00). Right after creation
  "Evaluated spend" showed €0.00: budgets are evaluated every 24 h on cost data that lags 8–24 h.
- Cost: free.
- Terraform resource: `azurerm_consumption_budget_subscription` (TODO (phase 6): verify name and arguments)

### 2. Resource group: rg-splunklab-gwc
- Date: 2026-11-21 · Phase: 1 · Related ADR: ADR-022
- Blade / path: Portal › Resource groups › + Create

| Tab | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription | Samir | ADR-003 |
| Basics | Resource group name | `rg-splunklab-gwc` | ADR-022: one RG = one lifecycle for the whole lab |
| Basics | Region | Germany West Central | ADR-002. An RG's region is where its metadata lives |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `shared` | ADR-022. `role=shared` for non-VM shared resources |

- Verification: RG overview shows location Germany West Central, the 4 tags **plus `created-on`**, added
  automatically by the inherited Azure Policy (confirms the policy noted in `docs/azure-environment.md`).
- Cost: free.
- Terraform resource: `azurerm_resource_group` (TODO (phase 6))
- Later fix: the tag key was saved as `"owner "` (trailing space) and corrected the same day; see ISS-010.

### 3. Virtual network: vnet-splunklab-gwc (+ 5 subnets)
- Date: 2026-11-21 · Phase: 1 · Related ADR: ADR-011, ADR-022, ADR-023
- Blade / path: Portal › Virtual networks › + Create (wizard tabs: Basics, Security, **Address space**, Tags, Review + create)

| Tab | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription / Resource group | Samir / `rg-splunklab-gwc` | ADR-003, ADR-022 |
| Basics | Name / Region | `vnet-splunklab-gwc` / Germany West Central | ADR-002, ADR-022 |
| Security | Encryption, Azure Bastion, Azure Firewall, DDoS protection | all off (defaults) | Tailscale replaces Bastion (ADR-012); DDoS plans denied by policy |
| Address space | Address space | `10.10.0.0/16` | Replaced the pre-filled `10.0.0.0/16` (ADR-011) |
| Address space | `default` subnet (10.0.0.0/24) | deleted | Replaced by the tier subnets |
| Address space | Allocate using IP address pools | off (default) | No central IPAM needed |
| Address space | Advertised address prefixes | none (default) | Only relevant for VPN/ExpressRoute gateways |
| Add a subnet (×5) | Subnet purpose | Default | |
| Add a subnet | IPv4 / IPv6 | IPv4 only | |
| Add a subnet | Names / ranges (/24 each) | `snet-mgmt` 10.10.1.0, `snet-idx` 10.10.2.0, `snet-search` 10.10.3.0, `snet-ingest` 10.10.4.0, `snet-access` 10.10.5.0 | [`network.md`](../../docs/architecture/network.md#address-plan); `snet-endpoints` skipped until needed |
| Add a subnet | Enable private subnet (no default outbound access) | **checked** (portal default for new VNets) | ADR-023: explicit outbound only |
| Add a subnet | NAT gateway / Network security group / Route table | None | NSGs come in step 4; NAT gateway in Phase 2 (ADR-023) |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022. "Resource: All resources selected" = the VNet only; subnets can't be tagged |

- Verification (laptop WSL, read-only):
  ```
  $ az network vnet subnet list -g rg-splunklab-gwc --vnet-name vnet-splunklab-gwc --subscription "Samir" \
      --query "[].{name:name, prefix:addressPrefix || addressPrefixes[0], defaultOutbound:defaultOutboundAccess}" -o table
  Name         Prefix        DefaultOutbound
  snet-mgmt    10.10.1.0/24  False
  snet-idx     10.10.2.0/24  False
  snet-search  10.10.3.0/24  False
  snet-ingest  10.10.4.0/24  False
  snet-access  10.10.5.0/24  False
  ```
  `az network vnet show` confirmed location `germanywestcentral`, address space `10.10.0.0/16`, the 4 tags + `created-on`.
  Azure auto-created `NetworkWatcherRG` (germanywestcentral) with a Network Watcher: expected, leave it.
- Tag key `"owner "` (trailing space, copied from the RG via the portal's tag-name suggestions) fixed the same day: ISS-010.
- Cost: free.
- Terraform resources: `azurerm_virtual_network`, `azurerm_subnet` with default outbound access explicitly disabled
  (TODO (phase 6): verify the argument name)

### 4. Network security groups: nsg-access (+ baseline NSGs)
- Date: 2026-11-21 · Phase: 1 · Related ADR: ADR-011, ADR-022, ADR-024
- Blade / path: Portal › Network security groups › + Create (tabs: Basics, Tags, Review + create; the breadcrumb
  shows "Network foundation | Network security groups"). Rules: NSG › Settings › Inbound security rules › + Add.
  Association: NSG › Settings › Subnets › + Associate.
- Rule set and reasons: [`network.md`](../../docs/architecture/network.md#nsg-rule-matrix) (ADR-024).

**`nsg-access`**

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription / Resource group / Region | Samir / `rg-splunklab-gwc` / Germany West Central | ADR-002, ADR-003, ADR-022 |
| Basics | Name | `nsg-access` | ADR-022 |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022 (keys typed, not picked from suggestions: ISS-010) |
| Inbound rule | `Allow-Tailscale-Direct-In` | Source: Service Tag `Internet`, ports `*` · Destination: IP Addresses `10.10.5.10` · Service: Custom · Port `41641` · UDP · Allow · Priority 100 · Description "Tailscale direct connections (ADR-024)" | ADR-024. Destination is the private IP: NSGs see inbound traffic after public → private translation |
| Inbound rule | `Deny-VNet-Inbound` | Source: Service Tag `VirtualNetwork`, ports `*` · Destination: Service Tag `VirtualNetwork` · Service: Custom · Port `*` · Any · **Deny** · Priority 4000 · Description "Override AllowVnetInBound (ADR-024)" | ADR-024. The portal shows two ⚠ warnings on this rule: expected, see `network.md` |
| Outbound rules | none added | Azure defaults kept | ADR-024 |
| Subnets | Associate | `vnet-splunklab-gwc` / `snet-access` | Subnet level only, no NIC NSGs (ADR-024) |

- Portal: the Protocol options are Any / TCP / UDP / **ICMPv4** / ICMPv6 (no plain "ICMP").
- Verification (laptop WSL, read-only):
  ```
  $ az network nsg rule list -g rg-splunklab-gwc --nsg-name nsg-access --subscription "Samir" \
      --query "[].{name:name, pri:priority, dir:direction, src:sourceAddressPrefix, dst:destinationAddressPrefix, port:destinationPortRange, proto:protocol, access:access}" -o table
  Name                       Pri    Dir      Src             Dst             Port    Proto    Access
  Allow-Tailscale-Direct-In  100    Inbound  Internet        10.10.5.10      41641   UDP      Allow
  Deny-VNet-Inbound          4000   Inbound  VirtualNetwork  VirtualNetwork  *       *        Deny
  ```
  `az network nsg show … --query tags` showed the 4 tags + `created-on`, no stray spaces. Subnet list:
  `snet-access` → `nsg-access`, the other four `None` at that point.
- Cost: free.
- Terraform resources: `azurerm_network_security_group`, `azurerm_network_security_rule`,
  `azurerm_subnet_network_security_group_association` (TODO (phase 6): verify names and arguments)

**Baseline NSGs** (`nsg-mgmt`, `nsg-idx`, `nsg-search`, `nsg-ingest`)

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription / Resource group / Region | Samir / `rg-splunklab-gwc` / Germany West Central | As `nsg-access` |
| Basics | Name | `nsg-mgmt`, `nsg-idx`, `nsg-search`, `nsg-ingest` | ADR-022 |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022 |
| Inbound rule | `Allow-SSH-From-Gw` | Source: IP Addresses `10.10.5.10`, ports `*` · Destination: IP Addresses = **own subnet CIDR** · Service: Custom · Port `22` · TCP · Allow · Priority 100 · Description "SSH from gw-01 (SNAT), ADR-024" | ADR-024: with Tailscale SNAT the source is `gw-01` |
| Inbound rule | `Allow-ICMP-From-Gw` | Same source/destination · Port `*` · **ICMPv4** · Allow · Priority 110 · Description "Ping/traceroute from gw-01, ADR-024" | Troubleshooting from the laptop |
| Inbound rule | `Deny-VNet-Inbound` | As in `nsg-access` (priority 4000) | ADR-024 |
| Outbound rules | none added | Azure defaults kept | ADR-024 |
| Subnets | Associate | `nsg-mgmt` → `snet-mgmt` (10.10.1.0/24) · `nsg-idx` → `snet-idx` (10.10.2.0/24) · `nsg-search` → `snet-search` (10.10.3.0/24) · `nsg-ingest` → `snet-ingest` (10.10.4.0/24) | One NSG per subnet (ADR-011) |

- Method: `nsg-mgmt` and `nsg-idx` in the portal; `nsg-search` and `nsg-ingest` with the az CLI at Samir's request
  (same settings): [`cli/nsg-baseline-create.sh`](cli/nsg-baseline-create.sh). A deliberate exception to ADR-010's
  portal-first approach for a repeated step.
- Protocol casing differs: portal-created rules store `TCP`/`ICMP`, CLI-created ones `Tcp`/`Icmp`. Same effect.
  TODO (phase 6): check whether the azurerm provider shows this as a diff on import/plan.
- Verification (laptop WSL, read-only, all 5 NSGs): [`cli/nsg-verify.sh`](cli/nsg-verify.sh). The rule lists matched
  the matrix in `network.md` exactly. Tags and associations:
  ```
  Name        Owner    Project     Env    Role     Keys
  nsg-access  samir    splunk-lab  lab    network  5
  nsg-idx     samir    splunk-lab  lab    network  5
  nsg-ingest  samir    splunk-lab  lab    network  5
  nsg-mgmt    samir    splunk-lab  lab    network  5
  nsg-search  samir    splunk-lab  lab    network  5

  snet-access     False   nsg-access
  snet-idx        False   nsg-idx
  snet-mgmt       False   nsg-mgmt
  snet-search     False   nsg-search
  snet-ingest     False   nsg-ingest
  ```
  (5 keys = the 4 ADR-022 tags + `created-on`; `False` = subnet still private after the association.)
- Cost: free.
