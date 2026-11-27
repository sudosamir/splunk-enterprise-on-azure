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
5. ~~Private DNS zone `splunklab.internal` + VNet link with autoregistration (ADR-029), just before `gw-01` so it
   registers itself~~ done, see entry 5
6. ~~`gw-01`: image `resf:rockylinux-x86_64:9-base` (Gen2, ADR-025; record the exact version; Marketplace terms
   accepted at Create), size **D2s_v6** (ADR-026), NIC/static IP 10.10.5.10, NIC NSG None, public IP `pip-gw-01`
   (ADR-023), tags~~ built, see entry 6
7. ~~`gw-01` follow-up: guest fix (ISS-016, ADR-034), Tailscale bootstrap, Auto-shutdown (ADR-027)~~ done, see entry 7.
   Auto-shutdown first trigger verified 2026-11-25 (ISS-017)
8. ~~NAT gateway `ng-splunklab-gwc` + `pip-ng-splunklab-gwc`~~ done 2026-11-26, see entry 8. Original plan:
   NAT gateway on the Splunk subnets (ADR-023): just before the first
   Splunk VM (Phase 2), because it bills 24/7 from creation (≈ $36.50/month). Plan (ADR-037):
   - Before: raise `budget-splunklab-monthly` from €50 to **€100** (Samir, 2026-11-26: Phase 2 fixed costs ≈ $48/month;
     €100 also covers Phases 3–4). Same thresholds; record it as an update in entry 1.
   - SKU **StandardV2**; region Germany West Central; RG `rg-splunklab-gwc`.
   - Outbound IP: **new** StandardV2 public IP `pip-ng-splunklab-gwc`. Read the portal's price for it: **stop** if it
     is clearly above $0.005/h, or if policy denies StandardV2.
   - Subnets: `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. **Not** `snet-access`.
   - Flow logs off; idle timeout default; tags `role=network` on both resources.
   - Click-by-click steps and the exact tab names: written at build time (📸 before Create).
   - Verify with read-only `az network nat gateway show` / `az network vnet subnet list`, using queries that print
     names only, never resource IDs (they contain the subscription ID).
9. ~~`splk-sa-01`~~ built 2026-11-26, see entry 9 (ISS-019 on the way). Original plan:
   `splk-sa-01` (ADR-036, ADR-038, ADR-039): same choices as `gw-01` (entry 6) except:
   - Basics: name `splk-sa-01`; image `resf:rockylinux-x86_64:9-base` (record the exact version).
   - Disks:
     - OS disk: image default, Standard SSD.
     - New data disk `disk-splk-sa-01-data`: 64 GiB Standard SSD, LUN 0, delete with VM. Host caching **None**
       (ADR-039, decided 2026-11-26).
   - Networking: `snet-search`; public IP **None**; NIC NSG None.
   - Management: Auto-shutdown on at Create (01:00, UTC+4, email 30 min before; ADR-027).
   - Monitoring: boot diagnostics on.
   - Advanced: Custom data = [`cloud-init/rocky9-baseline.yaml`](cloud-init/rocky9-baseline.yaml), pasted as is.
   - Tags: `role=standalone`, "All resources selected".
   - Cost: $0.121/h while running; disks ≈ $6/month while they exist.
10. ~~`splk-sa-01` first boot + static IP~~ done 2026-11-26, see entry 10 (ADR-038 verified). Original plan:
    `splk-sa-01` first boot (SSH as `labadmin` via the tailnet; NSG `Allow-SSH-From-Gw` already covers `snet-search`):
    - Samir adds a `Host splk-sa-01` entry to `~/.ssh/config` (ADR-035).
    - **Before any reboot**, run the ADR-038 checks. Also record:
      - `cloud-init --version`
      - `lsblk -f` and `df -h` (root layout, LVM or not)
      - `ls -l /dev/disk/azure/` (azure-vm-utils present?)
    - Then set the static IP **10.10.3.21** on the NIC. Azure deallocates and starts the VM: that boot is the
      second-boot test of the mask. Run the ADR-034 check, and confirm agent Ready and the DNS record → 10.10.3.21.
    - End the session with `scripts/lab-stop.sh`.
    - Data disk mount, OS prep and the Splunk install follow (runbook `splunk-install-rocky.md`, written while doing
      it).
11. ~~`nsg-search` rule for Splunk Web (TCP 8000 from `gw-01`)~~ done 2026-11-27, see entry 11 (opened together with
    the firewalld `splunk-web` service, ADR-045).

Re-check 2026-11-24 (laptop WSL, read-only `az`), all as logged: VNet, subnets and NSG associations (entries 3–4), all
custom NSG rules (4), DNS link and `gw-01` record (5), `gw-01`'s size, NIC and `pip-gw-01` settings (6), the Auto-shutdown
schedule and its tags (7). Not re-checked: entries 1–2, and the VM's image, disk and security settings in entry 6.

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
- **Update 2026-11-26 (session 11, Phase 2, build log item 8):** Amount €50 → **€100** (Portal › Subscriptions › Samir › Cost
  Management › Budgets › `budget-splunklab-monthly` › Edit budget). Nothing else changed: the 4 alerts are percentages,
  so they became €50 / €80 / €100 actual and €100 forecasted; same recipient, no action group. Why: Phase 2 fixed costs
  ≈ $48/month (NAT gateway); €100 also covers Phases 3–4. Verified with
  `az consumption budget list --subscription "Samir"` (amount 100.0, thresholds 50/80/100/100, end 2028-10-31).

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

### 5. Private DNS zone: splunklab.internal (+ VNet link)
- Date: 2026-11-23 · Phase: 1 · Related ADR: ADR-029
- Blade / path: Portal › top search bar "Private DNS zones" › **Network foundation › DNS › Private DNS zones** ›
  + Create. The wizard has the tabs Basics, Private DNS Zone Editor, **Virtual Network Links**, Tags, Review + Create.
  Link afterwards: zone › Virtual Network Links › + Add.

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription / Resource group | Samir / `rg-splunklab-gwc` | ADR-003, ADR-022 |
| Basics | Name | `splunklab.internal` | ADR-029 (two labels, no `.local`) |
| Basics | Resource group location | (Europe) Germany West Central, read-only | The zone itself is `global` |
| Private DNS Zone Editor | none | Skipped | Autoregistration creates the VM records |
| Virtual Network Links | none | Skipped by mistake; link added afterwards (below) | Next time: add the link here, in the same deployment |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022 |
| Add link | Link name | `link-vnet-splunklab-gwc` | Our naming choice (ADR-022 has no rule for links) |
| Add link | Subscription / Virtual network | Samir / `vnet-splunklab-gwc (rg-splunklab-gwc)` | "I know the resource ID" left unchecked |
| Add link | Enable auto registration | **On** | ADR-029: VMs register their own A records |
| Add link | Enable fallback to internet | Off (greyed out) | ResolutionPolicy applies to Private Link zones only |
| Add link | Tags | **No field in the form**: added with the CLI (below) | ADR-022 |

- Link tags (laptop WSL, mutating, free). `Merge` keeps the policy's `created-on`; `Replace` would drop it:
  ```
  $ LINK_ID=$(az network private-dns link vnet show -g rg-splunklab-gwc -z splunklab.internal \
      -n link-vnet-splunklab-gwc --subscription "Samir" --query id -o tsv)
  $ az tag update --resource-id "$LINK_ID" --operation Merge \
      --tags owner=samir project=splunk-lab env=lab role=network \
      --subscription "Samir" --query properties.tags -o json
  ```
- Verification (laptop WSL, read-only):
  ```
  $ az network private-dns zone list -g rg-splunklab-gwc --subscription "Samir" \
      --query "[].{name:name, state:provisioningState, records:numberOfRecordSets, links:numberOfVirtualNetworkLinks, linksAutoreg:numberOfVirtualNetworkLinksWithRegistration}" -o table
  $ az network private-dns link vnet list -g rg-splunklab-gwc -z splunklab.internal --subscription "Samir" \
      --query "[].{name:name, autoreg:registrationEnabled, linkState:virtualNetworkLinkState, provisioning:provisioningState, tags:tags}" -o json
  ```
  Zone: `Succeeded`, location `global`, 1 record set (`@` SOA), the 4 tags + `created-on`, no stray spaces.
  Link: `registrationEnabled: true`, `Completed` / `Succeeded`, to `vnet-splunklab-gwc`, 5 tags after the merge.
- Cost: ~$0.50/month per zone + $0.40 per million queries (ADR-029); the zone bills from creation.
- Terraform resources: `azurerm_private_dns_zone`, `azurerm_private_dns_zone_virtual_network_link`
  (`registration_enabled = true`) (TODO (phase 6): verify names and arguments)

### 6. Virtual machine: gw-01 (+ pip-gw-01, NIC, OS disk)
- Date: 2026-11-23 · Phase: 1 · Related ADR: ADR-022, ADR-023, ADR-024, ADR-025, ADR-026, ADR-027, ADR-032
- Blade / path: Portal › Virtual machines › + Create › Azure virtual machine. The portal opened its **preview
  Create-VM experience** (banner "This is a preview of a new Create-VM experience"); tabs Basics, Disks, Networking,
  Management, Monitoring, Advanced, Tags, Review + create. Static IP afterwards: VM › Networking › network interface
  (`gw-01297`) › Settings › IP configurations › ipconfig1.
- **Status: built.** The Tailscale bootstrap was blocked by [ISS-016](../../docs/issues.md) (VM agent unresponsive since
  the IP change); fixed and finished in entry 7.

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Subscription / Resource group | Samir / `rg-splunklab-gwc` | ADR-003, ADR-022 |
| Basics | Virtual machine name / Region | `gw-01` / (Europe) Germany West Central | ADR-022 (hostname = VM name), ADR-002 |
| Basics | Availability options | No infrastructure redundancy required | Single router; zones add nothing |
| Basics | Security type | Trusted launch: Secure Boot on, vTPM on, integrity monitoring off | Default; the image reports `TrustedLaunchSupported` |
| Basics | Image | See all images › search `rocky` › card **"Rocky Linux for x86_64 (AMD64) - Official"** (The Rocky Enterprise Software Foundation, Free) › Select ⌄ › **"Rocky Linux 9 - x64 Gen 2"** = `resf:rockylinux-x86_64:9-base` | ADR-025. The portal pre-selects Ubuntu. Third-party "Rocky Linux" cards add €0.016–0.031/h software fees |
| Basics | VM architecture / Azure Spot | x64 / off | |
| Basics | Size | `Standard_D2s_v6` (2 vCPU, 8 GiB) | ADR-026. Portal: $88.33/month if run 24/7 (= $0.121/h) |
| Basics | Authentication | SSH public key · username `labadmin` · "Use existing public key": `~/.ssh/splunk-lab.pub` | ADR-022. Dedicated lab key (ed25519, passphrase), created 2026-11-23; not the personal or academy key |
| Basics | Public inbound ports | **None** (portal default: "Allow selected ports: SSH (22)") | ADR-024: no SSH from the internet |
| Disks | OS disk size / type | Image default (10 GiB) / **Standard SSD (LRS)** (portal default: Premium SSD) | Policy: Standard SSD only. Billed as the 16 GiB tier: $1.20/month (Premium: $3.12) |
| Disks | Delete with VM / Encryption at host | On / off (greyed: "not registered for the selected subscription") | |
| Disks | Disk controller type | NVMe (shown on Review + create) | Required by D2s_v6 |
| Networking | Virtual network / Subnet | `vnet-splunklab-gwc` / `snet-access` (10.10.5.0/24) | ADR-022 |
| Networking | Public IP | Create new: `pip-gw-01`, Standard, IPv4, Static, Regional, **No Zone** | ADR-023. $3.65/month. No routing-preference field in the preview dialog (verified: `ipTags: []` = Microsoft network) |
| Networking | NIC network security group | **None** | ADR-024: the subnet has `nsg-access` (the portal's note recommends exactly that) |
| Networking | Delete public IP and NIC when VM is deleted | On | No orphaned IP that keeps billing |
| Networking | Accelerated networking / Load balancing | On (greyed: "This size requires accelerated networking") / None | MANA (ADR-025) |
| Networking | Private IP | No field in the wizard: Azure assigned 10.10.5.4 (dynamic) | Changed after Create (last row) |
| Management | Defender, managed identity, Entra ID login, backup, site recovery, periodic assessment, hotpatch | Defaults / off | |
| Management | Patch orchestration / IMDS + WireServer enforcement | Image default / Disabled (defaults) | |
| Management | **Auto-shutdown** | **Off at Create** (Samir's choice) | Enabled 2026-11-24 on VM › Operations › Auto-shutdown (ADR-027): see entry 7 |
| Monitoring | Alerts / Boot diagnostics / OS guest diagnostics / health monitoring | Off / **On (managed storage account, free)** / off / off | The serial log diagnosed ISS-016 |
| Advanced | Extensions, VM applications, custom data (cloud-init), capacity reservation | None | ADR-024: no secrets in custom data |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / **`gateway`**, each "All resources selected" | ADR-022 (`role=gateway` is our value for `gw-01` and everything created with it) |
| Review + create | Terms | Warning "Unable to retrieve prices and legal terms"; Create still accepted the `resf` Marketplace terms (plan `9-base` on the VM) | ADR-025 |
| After Create | NIC › IP configurations › ipconfig1 | Assignment **Static**, **10.10.5.10** (was 10.10.5.4 Dynamic). Save commits (Apply stays greyed) | ADR-022. Never set the IP inside the OS. **Azure deallocates and starts the VM** (Resource health); see ISS-016 |

- Verification (laptop WSL, read-only; queries never print the public IP):
  ```
  $ az vm show -d -g rg-splunklab-gwc -n gw-01 --subscription "Samir" \
      --query "{power:powerState, privateIp:privateIps, size:hardwareProfile.vmSize, image:storageProfile.imageReference, diskController:storageProfile.diskControllerType, osDiskType:storageProfile.osDisk.managedDisk.storageAccountType, security:securityProfile, bootDiag:diagnosticsProfile.bootDiagnostics.enabled, plan:plan, tags:tags}" -o json
  $ az network public-ip show -g rg-splunklab-gwc -n pip-gw-01 --subscription "Samir" \
      --query "{sku:sku.name, tier:sku.tier, alloc:publicIPAllocationMethod, zones:zones, ipTags:ipTags}" -o json
  $ az network private-dns record-set a list -g rg-splunklab-gwc -z splunklab.internal --subscription "Samir" \
      --query "[].{name:name, ip:aRecords[0].ipv4Address, autoreg:isAutoRegistered}" -o table
  ```
  - Image `resf` / `rockylinux-x86_64` / `9-base`, **exactVersion `9.9.20261112`**; plan `9-base` / `resf`.
  - TrustedLaunch, Secure Boot and vTPM true; NVMe; `StandardSSD_LRS`, delete option Delete; boot diagnostics on;
    VM tags = the 4 + `created-on`.
  - `pip-gw-01`: Standard, Static, Regional, no zone, `ipTags: []`.
  - DNS autoregistration: `gw-01` → 10.10.5.4 (TTL 10) after Create, **→ 10.10.5.10 after the IP change**
    (verified: the record follows a private-IP change).
  - Portal Properties after the IP change: Agent status Ready, version 2.16 (later unresponsive: ISS-016); OS rocky 9.9.
  - Tags on the NIC, OS disk and `pip-gw-01` checked 2026-11-24 (`az resource list`): all four ADR-022 tags, `role=gateway`.
- Cost: compute $0.121/h while running; OS disk ~$1.20/month and `pip-gw-01` $3.65/month while they exist.
- Terraform resources: `azurerm_linux_virtual_machine` (`source_image_reference` + `plan`, `secure_boot_enabled`,
  `vtpm_enabled`, `disk_controller_type`), `azurerm_network_interface` (set `private_ip_address_allocation = "Static"`
  and `10.10.5.10` **at creation**, which avoids the IP-change deallocate/start), `azurerm_public_ip`,
  `azurerm_marketplace_agreement` (TODO (phase 6): verify names and arguments)

### 7. gw-01 follow-up: guest fix, Tailscale bootstrap, Auto-shutdown
- Date: 2026-11-24 · Phase: 1 · Related ADR: ADR-034, ADR-024, ADR-032, ADR-027 · Issue: ISS-016
- Blade / path: Portal › Virtual machines › `gw-01` › Help › Serial console; Operations › Run command; Operations ›
  Auto-shutdown; Tailscale console › Settings › Keys

| Step | Setting | Value | Why / default? |
|---|---|---|---|
| Guest fix (Serial console, GRUB `rd.break`) | `/etc/udev/rules.d/60-net.rules` | symlink → `/dev/null`, then `touch /.autorelabel` | ISS-016 / ADR-034. Every Rocky 9 VM needs it before its 2nd boot |
| Run Command | Bootstrap part 1 (`infra/tailscale/gw-01-bootstrap.sh`) | Ran by itself at the first healthy boot (the 2026-11-23 command, queued) | Tailscale 1.104.7, `tailscaled` enabled, IP forwarding on; firewalld inactive, so no masquerade |
| Tailscale console › Keys | Auth key | Reusable off, 1 day, Ephemeral off, Tags `tag:subnet-router` (no "pre-approved" option shown: device approval is off) | ADR-032 |
| Run Command | Bootstrap part 2 | `tailscale up --auth-key=<redacted> --advertise-routes=10.10.0.0/16,168.63.129.16/32 --accept-dns=false` | Typed in the portal only. Routes auto-approved, expiry disabled |
| Auto-shutdown | Enabled / time / time zone | On / **1:00:00 AM** / **(UTC+04:00)** (Samir's local zone; the stored ID is a Windows time zone name) | ADR-027: local time zone set explicitly (the default is UTC) |
| Auto-shutdown | Notification | Yes, email 30 min before (address stays in Azure); no webhook | ADR-027 |

- Verification:
  - Run Command checks (ISS-016 Verification): `eth1` has no IP, `NM_UNMANAGED=1`, agent Ready, also after a
    deallocate/start.
  - Tailscale console: `gw-01` managed by `tag:subnet-router`, Subnets approved.
  - From the laptop: `tailscale ping` is direct, `Resolve-DnsName gw-01.splunklab.internal` → 10.10.5.10, and
    `ssh gw-01` works (host key fingerprint checked).
  - `az resource show ... --resource-type Microsoft.DevTestLab/schedules -n shutdown-computevm-gw-01` →
    `time: 0100`, `status: Enabled`, notification `Enabled`.
  - First trigger verified 2026-11-25: email 00:31, deallocated 01:02 UTC+4, graceful (ISS-017). Two short-lead tests on
    2026-11-24 (17:45 saved at 17:43; 19:24 set at 19:04) did not fire.
  - Schedule tags: the blade has no tags field, so the ADR-022 tags (`role=gateway`) were added 2026-11-24 with
    `az tag update --operation Merge` (keeps the policy's `created-on`).
  - Change only the time: `az resource update ... --set properties.dailyRecurrence.time=HHMM` (local time of the
    schedule's time zone; kept the time zone, notification and tags). `az vm auto-shutdown --time` is UTC.
- Terraform resources: `azurerm_dev_test_global_vm_shutdown_schedule`; the `60-net.rules` mask goes into cloud-init /
  custom data (ADR-034 TODO (phase 2)) (TODO (phase 6): verify names and arguments)

### 8. NAT gateway: ng-splunklab-gwc (+ pip-ng-splunklab-gwc)
- Date: 2026-11-26 (session 11) · Phase: 2 · Related ADR: ADR-023, ADR-037
- Blade / path: the IP first, as in Microsoft's V2 quickstart: Portal › Public IP addresses › + Create. Then Portal ›
  NAT gateways › + Create (breadcrumb "Network foundation | NAT gateways"); tabs Basics, Outbound IP, Networking, Tags,
  Review + create.
- Before: budget raised to €100 (entry 1 update).
- Price: the portal showed **no price** for the StandardV2 IP, and none is published (Retail Prices API: no V2 IP
  meter; pricing page: empty "Standardv2" column, checked 2026-11-26). Samir decided: proceed and read the real charge
  in Cost analysis after 24–48 h. Expected: like Standard, $0.005/h. The gateway costs the same as Standard ($0.045/h
  + $0.045/GB).

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Public IP › Basics | Subscription / RG / Region | Samir / `rg-splunklab-gwc` / Germany West Central | ADR-022 |
| Public IP › Basics | Name / IP version | `pip-ng-splunklab-gwc` / IPv4 | ADR-022 naming |
| Public IP › Basics | SKU / Tier | **StandardV2** / Regional | A V2 NAT gateway accepts only V2 IPs (ADR-037) |
| Public IP › Basics | Availability zone | **Zone-redundant** (the only choice for V2) | API shows `zones: 1, 2, 3` |
| Public IP › Basics | Assignment / Routing preference / Idle timeout | Static / Microsoft network / 4 | Defaults |
| Public IP › Basics | DNS name label / Domain name label scope (preview) | empty / None | Not needed |
| Public IP › Basics | DDoS protection type | **Network** (default) | Inherits the VNet's DDoS plan: none, so only the free built-in protection. IP Protection is paid (and preview for V2) |
| Public IP › Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022 |
| NAT gateway › Basics | Name / Region | `ng-splunklab-gwc` / Germany West Central | ADR-022 |
| NAT gateway › Basics | SKU | **StandardV2** | ADR-037. No Availability zone field: V2 is zone-redundant only |
| NAT gateway › Basics | NAT64 | Disabled (default; not in the docs we read) | IPv4-only VNet |
| NAT gateway › Basics | TCP idle timeout | 4 min (default; range 4–120) | |
| NAT gateway › Outbound IP | Public IP addresses (IPv4) | `pip-ng-splunklab-gwc` (existing); IPv6 and prefixes None | |
| NAT gateway › Networking | VNet / subnets | `vnet-splunklab-gwc` / **`snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`** | ADR-023: **not** `snet-access` (`gw-01` keeps its own IP for Tailscale direct). The V2 Create flow has this tab (the quickstart attached from the subnet side) |
| NAT gateway | Flow logs | Off (no field in the Create flow) | Would cost $4/month |
| NAT gateway › Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `network` | ADR-022 |

- Verification (laptop WSL, read-only; queries print names only, never IDs or the address):
  ```
  $ az network public-ip show -g rg-splunklab-gwc -n pip-ng-splunklab-gwc --subscription "Samir" \
      --query "{name:name, sku:sku.name, tier:sku.tier, zones:zones, alloc:publicIPAllocationMethod, state:provisioningState, tags:tags}" -o json
  $ az network nat gateway show -g rg-splunklab-gwc -n ng-splunklab-gwc --subscription "Samir" \
      --query "{name:name, sku:sku.name, idle:idleTimeoutInMinutes, zones:zones, state:provisioningState, tags:tags}" -o json
  $ az network nat gateway show -g rg-splunklab-gwc -n ng-splunklab-gwc --subscription "Samir" \
      --query "publicIpAddresses[].id" -o tsv | xargs -n1 basename
  $ az network vnet subnet list -g rg-splunklab-gwc --vnet-name vnet-splunklab-gwc --subscription "Samir" \
      --query "[].{name:name, natGw:natGateway!=null, defaultOutbound:defaultOutboundAccess}" -o table
  ```
  - IP: StandardV2, Regional, Static, zones `1, 2, 3`, Succeeded; tags clean (+ `created-on` from policy).
  - Gateway: StandardV2, idle 4, Succeeded, tags clean. `zones: null` in the API (V2 is zone-redundant by SKU per the
    FAQ; not verified further). One IP: `pip-ng-splunklab-gwc`.
  - Subnets: `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest` → NAT gateway; `snet-access` none. All five keep
    `defaultOutboundAccess: false`.
- Cost: gateway ≈ $32.85/month + IP (unpublished, ≈ $3.65 expected), 24/7 from creation, VMs running or not.
  TODO (phase 2): read the real V2 IP charge in Cost analysis (≥ 24–48 h after creation).
- Sources: NAT gateway V2 quickstart <https://learn.microsoft.com/en-us/azure/nat-gateway/quickstart-create-nat-gateway-v2>,
  NAT SKUs <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-sku>, FAQ
  <https://learn.microsoft.com/en-us/azure/nat-gateway/faq>, GA announcement (Azure Update 547772, "Launched", read via its data source
  <https://www.microsoft.com/releasecommunications/api/v2/azure/547772>; the updates page needs JavaScript) (all checked
  2026-11-26 via docs-verifier)
- Terraform resources: `azurerm_nat_gateway`, `azurerm_public_ip`, `azurerm_nat_gateway_public_ip_association`,
  `azurerm_subnet_nat_gateway_association`. The GA note said "Terraform support coming soon" for V2 (TODO (phase 6):
  verify that `azurerm` supports StandardV2, else `azapi`)

### 9. Virtual machine: splk-sa-01 (+ NIC, OS disk, data disk)
- Date: 2026-11-26 (session 11) · Phase: 2 · Related ADR: ADR-036, ADR-038, ADR-039 (and entry 6 choices) · Issue: ISS-019
- Blade / path: Portal › Virtual machines › + Create › Azure virtual machine (preview Create-VM experience, as in
  entry 6). Auto-shutdown afterwards: VM › Operations › Auto-shutdown.
- **Status: built** on the 4th attempt. Attempts 1–2: "Unable to validate. Deployment options are unavailable", Create
  greyed out, caused by non-ASCII `›` in the custom data ([ISS-019](../../docs/issues.md)). Fixed by making
  `rocky9-baseline.yaml` ASCII-only.
- Only the differences from entry 6 are listed; everything else is as in entry 6.

| Tab / pane | Setting | Value | Why / default? |
|---|---|---|---|
| Basics | Virtual machine name | `splk-sa-01` | ADR-036 |
| Basics | Security type › Configure security features | Secure Boot on, **vTPM on**, integrity monitoring off | vTPM came back **off** on a later attempt; check this link before Create |
| Basics | Image / Size | `resf:rockylinux-x86_64:9-base` (same card as entry 6) / `Standard_D2s_v6` | ADR-025, ADR-026 |
| Disks | OS disk type | **Standard SSD (LRS)**, image default size (10 GiB) | Portal default: Premium SSD (policy: Standard SSD only) |
| Disks | Data disk › Create and attach a new disk | `disk-splk-sa-01-data`, Source None (empty disk), **Standard SSD LRS 64 GiB (E6)**, platform-managed key, shared disk No, **Delete disk with VM: on** | ADR-039. Portal defaults: **Premium SSD P6** and Delete with VM **off** |
| Disks | Data disk row | LUN 0, **Host caching: None** | ADR-039. Portal default: **Read/Write** (the docs disagreed: ReadOnly vs "not enabled") |
| Networking | Subnet / Public IP / NIC NSG | `snet-search` (10.10.3.0/24) / **None** / None | ADR-036, ADR-012; the portal's note recommends the subnet's `nsg-search` |
| Networking | Delete NIC when VM is deleted | **On** | Portal default: off when there is no public IP |
| Networking | Private IP | No field: Azure assigned 10.10.3.4 (dynamic) | Static 10.10.3.21 after Create (entry 10) |
| Management | Auto-shutdown | **Off at Create** (attempt 2 tested it as a suspect; not the cause), enabled right after Create | See the Auto-shutdown row below |
| Advanced | Custom data | [`cloud-init/rocky9-baseline.yaml`](cloud-init/rocky9-baseline.yaml), copied from the file in VS Code (ASCII-only) | ADR-038. Summary shows `Cloud init: Yes` |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / **`standalone`**, "All resources selected" | ADR-022. The summary also lists types not created (VNet, NSG, vault, ...): existing resources kept their tags (checked) |
| Review + create | Estimate | Basics $88.33 + Disks $6.00 = $94.33/month if run 24/7; "Unable to retrieve prices and legal terms" as in entry 6 | Terms already accepted for `resf` (`az vm image terms show` → `accepted: true`) |
| After Create | Auto-shutdown | On, **1:00:00 AM**, **(UTC+04:00) Baku** (`Azerbaijan Standard Time`), notification Yes, 30 min, the same email as `gw-01` (the blade pre-fills the tenant address: changed) | ADR-027 |

- Verification (laptop WSL, read-only; queries print no IDs or public IPs):
  ```
  $ az vm show -d -g rg-splunklab-gwc -n splk-sa-01 --subscription "Samir" \
      --query "{power:powerState, privateIp:privateIps, publicIp:publicIps, size:hardwareProfile.vmSize, image:{publisher:storageProfile.imageReference.publisher, offer:storageProfile.imageReference.offer, sku:storageProfile.imageReference.sku, exactVersion:storageProfile.imageReference.exactVersion}, plan:plan, diskController:storageProfile.diskControllerType, osDisk:{type:storageProfile.osDisk.managedDisk.storageAccountType, caching:storageProfile.osDisk.caching, del:storageProfile.osDisk.deleteOption}, dataDisks:storageProfile.dataDisks[].{name:name, lun:lun, caching:caching, type:managedDisk.storageAccountType, del:deleteOption}, security:securityProfile.{type:securityType, secureBoot:uefiSettings.secureBootEnabled, vTpm:uefiSettings.vTpmEnabled}, bootDiag:diagnosticsProfile.bootDiagnostics.enabled, tags:tags}" -o json
  $ az network nic list -g rg-splunklab-gwc --subscription "Samir" \
      --query "[?virtualMachine!=null && ends_with(virtualMachine.id, '/splk-sa-01')].{name:name, ip:ipConfigurations[0].privateIPAddress, alloc:ipConfigurations[0].privateIPAllocationMethod, inSnetSearch:ends_with(ipConfigurations[0].subnet.id, '/snet-search'), hasPip:ipConfigurations[0].publicIPAddress!=null, accel:enableAcceleratedNetworking, nicNsg:networkSecurityGroup!=null, tags:tags}" -o json
  $ az disk list -g rg-splunklab-gwc --subscription "Samir" --query "[?contains(name, 'splk-sa-01')].{name:name, sizeGB:diskSizeGB, state:diskState, tags:tags}" -o json
  $ az vm get-instance-view -g rg-splunklab-gwc -n splk-sa-01 --subscription "Samir" \
      --query "{agent:instanceView.vmAgent.vmAgentVersion, agentStatus:instanceView.vmAgent.statuses[0].displayStatus, os:instanceView.osName, ver:instanceView.osVersion}" -o json
  ```
  - Image `resf` / `rockylinux-x86_64` / `9-base`, **exactVersion 9.9.20261112**, plan `9-base`. TrustedLaunch, Secure
    Boot and vTPM true. NVMe. Boot diagnostics on. Agent Ready (version 2.16), rocky 9.9.
  - OS disk `splk-sa-01_OsDisk_1_<hash>` 10 GB StandardSSD_LRS, caching ReadWrite (Azure's OS-disk default), Delete.
    Data disk `disk-splk-sa-01-data` 64 GB StandardSSD_LRS, LUN 0, **caching None**, Delete.
  - NIC `splk-sa-01650`: `snet-search`, 10.10.3.4 Dynamic, no public IP, no NIC NSG, accelerated networking on.
  - Tags (VM, NIC, both disks): the 4 ADR-022 tags with `role=standalone` + `created-on`. VNet and `nsg-search` still
    `role=network`.
  - DNS autoregistration: `splk-sa-01` → 10.10.3.4. While `gw-01` was deallocated, its record was **not** in the zone;
    after `gw-01` started it was back (10.10.5.10, TTL 10). Observed 2026-11-26, not checked against the docs.
  - Auto-shutdown schedule `shutdown-computevm-splk-sa-01`: Enabled, `0100`, `Azerbaijan Standard Time`, notification
    30 min; recipient equal to `gw-01`'s (compared without printing).
- Cost: compute $0.121/h while running; OS disk ~$1.20/month and data disk $4.80/month while they exist. Quota with both
  VMs: 4 of 33 regional, Dsv6 4 of 10.
- Terraform resources: as entry 6, plus `azurerm_managed_disk` + `azurerm_virtual_machine_data_disk_attachment`
  (`caching = "None"`), `custom_data = filebase64(".../rocky9-baseline.yaml")` (TODO (phase 6): verify names and
  arguments)

### 10. splk-sa-01 first boot, static IP, second boot
- Date: 2026-11-26 (session 11) · Phase: 2 · Related ADR: ADR-038, ADR-034, ADR-035, ADR-022 · Issue: ISS-016, ISS-019
- Path: `az vm start` for `gw-01` (laptop WSL); `~/.ssh/config` `Host splk-sa-01` (HostName
  `splk-sa-01.splunklab.internal`, user `labadmin`, the lab key; ADR-035); `ssh splk-sa-01` over the tailnet. Static IP:
  VM › Networking › NIC `splk-sa-01650` › Settings › IP configurations › ipconfig1.
- Schedule tags: `az tag update --operation Merge` on `shutdown-computevm-splk-sa-01` (4 ADR-022 tags, `role=standalone`;
  `created-on` kept), as for `gw-01` in entry 7.

| Step | Check (on `splk-sa-01` unless noted) | Result |
|---|---|---|
| Boot 1 | `ls -lZ /etc/udev/rules.d/60-net.rules` | `-> /dev/null`, `system_u:object_r:udev_rules_t:s0`, created 13:20 (boot 1) |
| Boot 1 | `cloud-init status --long` | `status: done`, `errors: []`, `detail: DataSourceAzure [seed=/dev/sr0]` |
| Boot 1 | `sudo grep -i bootcmd /var/log/cloud-init.log` | `config-bootcmd ran successfully`, frequency **always**, stage `init-network` |
| Boot 1 | `cloud-init --version` | 24.4 (`24.4-8.el9_8.1.rocky.0.1`) |
| Boot 1 | `lsblk -f`, `df -h` | **No LVM.** `nvme0n1`: p1 (no fs), p2 vfat EFI 100M `/boot/efi`, p3 XFS 1G `/boot`, p4 XFS 8.9G `/`. Data disk `nvme0n2` (no fs). **No temp disk** |
| Boot 1 | `ls -l /dev/disk/azure/` | `os`, `os-part1..4`, `data/`: Azure's stable disk links exist (azure-vm-utils or equivalent rules; package not checked) |
| Boot 1 | `ip -br addr` | `eth0` 10.10.3.4/24; `eth1` (MANA VF) UP, no IP |
| Boot 1 | `curl -sI https://dl.rockylinux.org/pub/rocky/` | `HTTP/2 200`: outbound through the NAT gateway works |
| Static IP | ipconfig1: **Static, 10.10.3.21**, Save (VM running) | Azure restarted the VM by itself (boot 2 at 13:46) |
| Boot 2 | `uptime -s` | 13:46:42 (a new boot) |
| Boot 2 | `ip -br addr` | `eth0` **10.10.3.21/24**; `eth1` UP, **no IP** |
| Boot 2 | `udevadm info /sys/class/net/eth1 \| grep NM_UNMANAGED` | `E: NM_UNMANAGED=1` |
| Boot 2 | `nmcli -t -f DEVICE,STATE device` | `eth0:connected`, `eth1:unmanaged` |
| Boot 2 | `ls -lZ .../60-net.rules` | still `-> /dev/null`; timestamp 13:46: `bootcmd` re-created it on boot 2 |
| Boot 2 | `sudo grep -c 'config-bootcmd ran successfully' /var/log/cloud-init.log` | `2` (once per boot) |
| Azure (WSL) | `az vm get-instance-view` / `az network nic show` / private DNS record list | Agent **Ready**; NIC Static 10.10.3.21; `splk-sa-01` → 10.10.3.21, `gw-01` → 10.10.5.10 |

- Result: **ADR-038 verified.** The ISS-016 boot passed with no serial-console rescue. ISS-019's fix is verified too:
  the custom data arrived intact.
- Data disk (same session, guest-side, so it lives in the runbook): GPT + one partition on `/dev/disk/azure/data/by-lun/0`
  (Azure adds no `0-part1` link), XFS label `splunk`, fstab `UUID=<fs-uuid> /opt/splunk xfs defaults,nofail 0 0`,
  `restorecon` (`unlabeled_t` → `usr_t`). Boot 3 (`sudo reboot`): `opt-splunk.mount` active, mask still holding, bootcmd
  count 3. Steps: [`splunk-install-rocky.md`](../../docs/runbooks/splunk-install-rocky.md) section 1.
- Next on this VM: OS prep (incl. `splunk:splunk` ownership of `/opt/splunk`), Splunk 10.6 install.
- Session ended with `scripts/lab-stop.sh`: both VMs deallocated ("OK 0 lab VMs left running").

### 11. NSG rule: Allow-SplunkWeb-From-Gw (nsg-search)
- Date: 2026-11-27 (session 13) · Phase: 2 · Related ADR: ADR-024, ADR-028, ADR-045, ADR-046
- Blade / path: Portal › `nsg-search` › Settings › Inbound security rules › + Add (same pattern as entry 4's
  `Allow-SSH-From-Gw`)

| Tab | Setting | Value | Why / default? |
|---|---|---|---|
| Add inbound security rule | Source | IP Addresses `10.10.5.10`, source ports `*` | Tailnet traffic arrives SNATed from `gw-01` (ADR-028) |
| | Destination | IP Addresses `10.10.3.0/24` (own subnet CIDR) | Same as the SSH/ICMP rules; also covers the later search heads and MC in `snet-search` |
| | Service · port · protocol | Custom · `8000` · TCP | Splunk Web; HTTP now, HTTPS later on the same port (ADR-046) |
| | Action · priority | Allow · `120` | Admin band 100–199 from `gw-01` (`network.md`), after SSH 100 and ICMP 110 |
| | Name · description | `Allow-SplunkWeb-From-Gw` · "Splunk Web from gw-01 (SNAT), ADR-024, ADR-045" | |

- Verification (laptop WSL, read-only): `az network nsg rule list -g rg-splunklab-gwc --nsg-name nsg-search
  --subscription "Samir" --query "sort_by([], &priority)[].{…}" -o table` → 100 `Allow-SSH-From-Gw`, 110
  `Allow-ICMP-From-Gw`, **120 `Allow-SplunkWeb-From-Gw` 10.10.5.10 → 10.10.3.0/24, 8000, TCP, Allow**, 4000
  `Deny-VNet-Inbound`. The portal stored the protocol as `TCP`; the entry 4 rules show `Tcp` (case only; check in the
  Terraform import).
- Proof of both layers (guest side, ADR-045): with only this rule, firewalld logged
  `filter_IN_public_REJECT: … SRC=10.10.5.10 … DPT=8000 … SYN`; after the `splunk-web` firewalld service, the login
  page loaded by FQDN from the laptop.
- 📸 Screenshot of the saved rule: `screenshots/2026-11-27-13-phase2-splunk-install/` (gitignored).
- Terraform resource: `azurerm_network_security_rule` (TODO (phase 6))
