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
4. NSGs per subnet + rules + subnet associations
5. `gw-01`: image URN (official Rocky 9, publisher `resf`, Gen2), size, NIC/static IP, public IP `pip-gw-01`
   (ADR-023), tags, auto-shutdown
6. NAT gateway `ng-splunklab-gwc` + `pip-ng-splunklab-gwc` on the Splunk subnets (ADR-023): just before the first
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
