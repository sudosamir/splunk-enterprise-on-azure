# Reading list

Every official page we have read for this lab, grouped by topic. Use it to find a page again without searching the
journals, and to see when we last checked it.

- **Updated at `/session-end`**: every page opened in the session gets a row, whether or not it ended up cited.
  This includes the "start here" page from `/session-start`.
- **Cited in:** the ADRs (`docs/decisions.md`), issues (`docs/issues.md`), notes and docs that rely on the page.
  Those files keep citing their own sources; this list is the index, not a replacement.
- **Checked:** the date we last opened the page and confirmed what we took from it. `to verify` means it is
  cited but nobody has opened it yet. Docs change, so re-check old dates before relying on a detail.
- Seeded on 2026-11-23 from the sources already cited in the repo. The dates come from the ADR Sources headers,
  the note headers and the 2026-11-21 planning journal.

## Exam (SPLK-1003)
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [SPLK-1003 blueprint (PDF)](https://www.splunk.com/en_us/pdfs/training/splunk-test-blueprint-enterprise-admin.pdf) | Exam sections and weights | ADR-009, [blueprint map](exam/splk-1003-blueprint-map.md) | 2026-11-21 (Samir) |
| [Splunk Enterprise Certified Admin exam page](https://www.splunk.com/en_us/training/certification-track/splunk-enterprise-certified-admin.html) | Format, length, prerequisite | [blueprint map](exam/splk-1003-blueprint-map.md) | 2026-11-21 (Samir) |

## Splunk Enterprise 10.6
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [What's new in 10.6](https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/whats-new) | 10.6 changes vs 9.x course material | ADR-005 | 2026-11-21 |
| [KV store administration](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-the-app-key-value-store) | KV store changes in 10.x | ADR-005 | 2026-11-21 |
| [System requirements (on-premises)](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises) | Rocky Linux 9 x86_64 and XFS supported; no kernel list in 10.6; ulimit minimums 64000 / 16000 / unlimited (also served under `get-started/…`) | ADR-006, ADR-039, ADR-040 | 2026-11-26 |
| [Types of licenses](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configure-splunk-licenses/types-of-splunk-enterprise-licenses) | Developer license: 10 GB/day, 6 months, renewal | ADR-007 | 2026-11-21 |
| [Configure a license manager](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configure-splunk-licenses/configure-a-license-manager) | License Manager role | ADR-007 | 2026-11-21 |
| [Developer license sign-up](https://dev.splunk.com/enterprise/dev_license/) | Getting the license | ADR-007 | 2026-11-21 |
| [Splunk Validated Architectures](https://help.splunk.com/en/data-management/splunk-validated-architectures) | Reference topologies | ADR-009, ADR-015 | 2026-11-21 |
| [Plan an agent management deployment](https://help.splunk.com/en/splunk-enterprise/administer/update-your-deployment/10.6/configure-the-agent-management-system/plan-a-deployment) | DS limits; never with the CM | ADR-013, [topology.md](architecture/topology.md) | 2026-11-21 |
| [Components that help to manage your deployment](https://help.splunk.com/en/splunk-enterprise/administer/distributed-deployment-manual/10.6/overview-of-splunk-enterprise-distributed-deployments/components-that-help-to-manage-your-deployment) | Colocation table | ADR-013, [topology.md](architecture/topology.md) | 2026-11-21 |
| [SHC system requirements](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/system-requirements-and-other-deployment-considerations-for-search-head-clusters) | Deployer placement, member count; synchronize clocks (NTP) | ADR-013, ADR-014, ADR-042, [topology.md](architecture/topology.md) | 2026-11-26 |
| [Use the deployer to distribute apps](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/update-search-head-cluster-members/use-the-deployer-to-distribute-apps-and-configuration-updates) | Deployer role | ADR-013 | 2026-11-21 |
| [Which instance should host the monitoring console](https://help.splunk.com/en/splunk-enterprise/administer/monitor/10.6/configure-the-monitoring-console/which-instance-should-host-the-console) | MC placement | ADR-013, [topology.md](architecture/topology.md) | 2026-11-21 |
| [Deploy a single-member SHC](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/deploy-a-single-member-search-head-cluster) | Why not two members | ADR-014 | 2026-11-21 |
| [server.conf spec (10.6.1)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/server.conf) | `[clustering]` RF/SF defaults, `[diskUsage]` minFreeSpace (default 5000 MiB; watches index partitions and the dispatch dir) | ADR-015, ADR-039 | 2026-11-26 |
| [server.conf spec (10.6.0)](https://help.splunk.com/en/data-management/splunk-enterprise-admin-manual/10.6/configuration-file-reference/10.6.0-configuration-file-reference/server.conf) | `serverName` | ADR-029 | 2026-11-22 |
| [Get data from network sources](https://help.splunk.com/en/splunk-enterprise/get-started/get-data-in/10.6/get-data-from-network-sources) | Syslog input options | ADR-016 | 2026-11-21 |
| [Splunk Connect for Syslog](https://splunk.github.io/splunk-connect-for-syslog/main/) | SC4S option | ADR-016 | 2026-11-21 |
| [Reference hardware](https://help.splunk.com/en/splunk-enterprise/get-started/deployment-capacity-manual/10.6/performance-reference/reference-hardware) | Sizing vs lab sizes; "index storage … separate volume from the operating system"; 800 IOPS for the install volume | ADR-018, ADR-039, [sizing.md](architecture/sizing.md) | 2026-11-26 |
| [Install a *nix universal forwarder](https://help.splunk.com/en/splunk-enterprise/forward-and-process-data/universal-forwarder-manual/10.6/install-the-universal-forwarder/install-a-nix-universal-forwarder) | `splunkfwd` user (UF only, since 9.1) | ADR-022 | 2026-11-26 |
| [System requirements (9.4)](https://help.splunk.com/en/splunk-enterprise/get-started/install-and-upgrade/9.4/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises) | Comparison: 9.x also lists distributions, not kernels | not cited | 2026-11-26 |
| [Install on Linux](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/install-on-linux) | RPM to `/opt/splunk` (`--prefix`); "does not create the `splunk` user" (tar section) | ADR-039, ADR-043 | 2026-11-26 |
| [Run as a different or non-root user](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/run-splunk-enterprise-as-a-different-or-non-root-user) | 10.2+: not as root by default (`--run-as-root` override); bare `groupadd`/`useradd`; install → don't start → `chown -R` → start | ADR-043, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [Run as a systemd service](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service) | `-systemd-managed 1`, `Splunkd.service`, `Limit*`/`TasksMax`; generated unit has only `LimitNOFILE=65536`, `LimitRTPRIO`, `MemoryMax`; re-running boot-start rewrites it; no drop-ins mentioned | ADR-040, ADR-043, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [Configure Splunk to start at boot time](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/configure-splunk-enterprise-to-start-at-boot-time) | Default is still init.d; needs root | not cited (Phase 2 install) | 2026-11-26 |
| [Start Splunk for the first time](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/start-using-splunk-enterprise/start-splunk-enterprise-for-the-first-time) | First-start checks: no hardware/THP/ulimit checks | not cited (Phase 2 install) | 2026-11-26 |
| [Create secure administrator credentials](https://help.splunk.com/en/splunk-enterprise/administer/manage-users-and-security/10.6/install-splunk-enterprise-securely/create-secure-administrator-credentials) | Hashed `user-seed.conf` vs `--seed-passwd` | not cited (Phase 2 install) | 2026-11-26 |
| [Deprecated features (10.6)](https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/deprecated-features) | Running as root deprecated since 10.0; no OS removed in 10.6 | ADR-043 | 2026-11-26 |
| [Splunk and THP (known issues)](https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/known-issues-for-this-release/transparent-huge-memory-pages-and-splunk-performance) · [short link](https://help.splunk.com/?resourceId=Splunk_ReleaseNotes_SplunkandTHP) | "turn off THP … for all machines that run Splunk software"; THP **and** direct memory compaction; no method given | ADR-041, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [ulimit errors in splunkd.log](https://help.splunk.com/en/splunk-enterprise/administer/troubleshoot/10.6/system-administration-problems/i-get-errors-about-ulimit-in-splunkd.log) | splunkd reports its ulimits at every start | ADR-040 | 2026-11-26 |
| [health.conf spec (10.6.0)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.0-configuration-file-reference/health.conf) | No THP or ulimit health-report feature | not cited | 2026-11-26 |
| [Upgrade on UNIX](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/upgrade-or-migrate-splunk-enterprise/upgrade-on-unix) | Doesn't mention the systemd unit file | ADR-040 | 2026-11-26 |
| [About upgrading to 10.6](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/upgrade-or-migrate-splunk-enterprise/about-upgrading-to-10.6-read-this-first) | Root blocked by default since 10.2 | ADR-043 | 2026-11-26 |
| [Indexer cluster system requirements](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/deploy-the-indexer-cluster/system-requirements-and-other-deployment-considerations-for-indexer-clusters) | "synchronize the system clocks on all machines … NTP" | ADR-042, [time-sync-chrony](../notes/azure/time-sync-chrony.md) | 2026-11-26 |
| [Distributed search system requirements](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-distributed-search/system-requirements-and-other-deployment-considerations-for-distributed-search) | Clock sync; bundle replication and search failures otherwise | ADR-042 | 2026-11-26 |
| [UF: manage a Linux least-privileged user](https://help.splunk.com/en/splunk-cloud-platform/forward-and-process-data/universal-forwarder-manual/10.6/working-with-the-universal-forwarder/manage-a-linux-least-privileged-user) | UF unit file "can be overwritten during upgrade" or by boot-start (UF only) | not cited | 2026-11-26 |
| [Set limits on disk usage](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/manage-index-storage/set-limits-on-disk-usage) | Below minFreeSpace "Indexing is paused"; data can be lost | ADR-039 | 2026-11-26 |
| [Use multiple partitions for index data](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/manage-index-storage/use-multiple-partitions-for-index-data) | Moving index storage to other volumes | not cited | 2026-11-26 |

## Azure: quotas, billing and cost
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [vCPU quotas](https://learn.microsoft.com/en-us/azure/virtual-machines/quotas) | Regional and family quotas | ADR-004, [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [VM states and billing](https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing) | Stopped vs deallocated; doesn't mention auto-shutdown | ADR-001, ADR-027, ISS-017, [cost-and-budgets](../notes/azure/cost-and-budgets.md) | 2026-11-24 |
| [Create and manage budgets](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets) | Budgets only alert; evaluated every 24 h; forecasted alerts | [cost-and-budgets](../notes/azure/cost-and-budgets.md), [azure-environment.md](azure-environment.md) | 2026-11-23 |
| [Understand Cost Management data](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/understand-cost-mgt-data) | Supported offers; data delay (8–24 h MCA, up to 72 h pay-as-you-go) | [cost-and-budgets](../notes/azure/cost-and-budgets.md), [azure-environment.md](azure-environment.md) | 2026-11-23 |
| [Cost analysis quickstart (forecast)](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/quick-acm-cost-analysis) | Forecast = linear regression over recent history | [cost-and-budgets](../notes/azure/cost-and-budgets.md) | 2026-11-23 |
| [Cost Management overview](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/overview-cost-management) | What Cost Management does | [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [Cost Management pricing](https://azure.microsoft.com/en-us/pricing/details/cost-management/) | Cost Management itself is free | [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [NAT gateway pricing](https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/) | ~$36.50/month; "There is no cost difference between the two SKUs"; amounts load with JavaScript ("$-" placeholders when fetched) | ADR-023, [cost-and-budgets](../notes/azure/cost-and-budgets.md), [nat-gateway](../notes/azure/nat-gateway.md), [build log 8](../infra/azure/portal-build-log.md) | 2026-11-26 |
| [IP address pricing](https://azure.microsoft.com/en-us/pricing/details/ip-addresses/) | Public IP cost; a "Standardv2 (ARM)" column exists but shows no amount (2026-11-26) | ADR-023, [cost-and-budgets](../notes/azure/cost-and-budgets.md), [azure-environment.md](azure-environment.md), [build log 8](../infra/azure/portal-build-log.md) | 2026-11-26 |
| [Azure Retail Prices API](https://prices.azure.com/api/retail/prices) | Exact regional prices via `curl`; no StandardV2 NAT hourly or V2 public IP meter yet (2026-11-26) | ADR-023, ADR-026, ADR-037, [sizing.md](architecture/sizing.md), [cost-and-budgets](../notes/azure/cost-and-budgets.md), [nat-gateway](../notes/azure/nat-gateway.md), [build log 8](../infra/azure/portal-build-log.md) | 2026-11-26 |
| [VPN Gateway](https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways) | Hourly cost (policy denies it anyway) | ADR-012, [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [`az consumption usage`](https://learn.microsoft.com/en-us/cli/azure/consumption/usage) | Empty cost fields | ISS-014 | to verify |
| [Usage details best practices](https://learn.microsoft.com/en-us/azure/cost-management-billing/automate/usage-details-best-practices) | Legacy vs modern usage records | ISS-014 | to verify |
| [Cost Management Query API](https://learn.microsoft.com/en-us/rest/api/cost-management/query/usage) | Possible CLI-free cost query | ISS-014 | to verify |

## Azure: networking and DNS
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [VNet overview](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-overview) | What a VNet is; default routing between subnets; its "outbound by default" doesn't fit private subnets | [vnet-subnets](../notes/azure/vnet-subnets.md) | 2026-11-24 |
| [VNet FAQ](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq) | 5 reserved IPs per subnet; nothing on the split 100.64.0.0/10 routes (opened 2026-11-24) | ADR-011, [network.md](architecture/network.md), [vnet-subnets](../notes/azure/vnet-subnets.md) | 2026-11-21 |
| [NSG overview](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview) | Default rules | ADR-011, ADR-024, [nsg](../notes/azure/nsg.md), [network.md](architecture/network.md) | 2026-11-21 |
| [How NSGs filter traffic](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works) | Subnet + NIC NSG evaluation order | ADR-024, [nsg](../notes/azure/nsg.md), [network.md](architecture/network.md) | 2026-11-21 |
| [Service tags](https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview) | What `VirtualNetwork` includes | ADR-011, ADR-024, [nsg](../notes/azure/nsg.md) | 2026-11-21 |
| [Public IP addresses](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses) | Standard SKU closed by default; StandardV2 IPs (zone-redundant, static, only for StandardV2 resources; no Routing preference Internet, no Global tier) | ADR-024, ADR-037, [nsg](../notes/azure/nsg.md), [azure-environment.md](azure-environment.md), [nat-gateway](../notes/azure/nat-gateway.md) | 2026-11-26 |
| [What is IP address 168.63.129.16](https://learn.microsoft.com/en-us/azure/virtual-network/what-is-ip-address-168-63-129-16) | Azure DNS / platform IP | [network.md](architecture/network.md), [nsg](../notes/azure/nsg.md) | 2026-11-21 |
| [IP flow verify](https://learn.microsoft.com/en-us/azure/network-watcher/ip-flow-verify-overview) | Testing NSG rules | [nsg](../notes/azure/nsg.md) | to verify |
| [Default outbound access](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access) | Private subnets by default | ADR-011, ADR-023, [outbound-and-private-subnets](../notes/azure/outbound-and-private-subnets.md) | 2026-11-21 |
| [Private subnets by default (Tech Community blog)](https://techcommunity.microsoft.com/t5/azure-networking-blog/private-subnets-by-default-in-azure-virtual-networks-what/ba-p/4513778) | Background on the 2026 change | [azure-environment.md](azure-environment.md) | to verify |
| [NAT gateway overview](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview) | Outbound for Splunk subnets; precedence over instance IPs; "Standard public IPs aren't supported with StandardV2" | ADR-023, ADR-037, [outbound-and-private-subnets](../notes/azure/outbound-and-private-subnets.md), [nat-gateway](../notes/azure/nat-gateway.md) | 2026-11-26 |
| [NAT gateway SKUs](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-sku) | Standard vs StandardV2 table; unsupported regions; no in-place upgrade; known issues (instance-level IPs, service endpoints) | ADR-037, [nat-gateway](../notes/azure/nat-gateway.md), [build log 8](../infra/azure/portal-build-log.md) | 2026-11-26 |
| [NAT gateway FAQ](https://learn.microsoft.com/en-us/azure/nat-gateway/faq) | Standard zonal vs StandardV2 zone-redundant only; can be deployed without IP or subnet; idle timeout 4–120 | ADR-037, [nat-gateway](../notes/azure/nat-gateway.md), [build log 8](../infra/azure/portal-build-log.md) | 2026-11-26 |
| [Reliability in NAT Gateway](https://learn.microsoft.com/en-us/azure/reliability/reliability-nat-gateway) | "We recommend the StandardV2 SKU" | ADR-037 | 2026-11-26 |
| [Migrate to StandardV2](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-gateway-v2-migrate) | Portal: "Select StandardV2 as the SKU" | ADR-037 | 2026-11-26 |
| [Quickstart: StandardV2 NAT gateway](https://learn.microsoft.com/en-us/azure/nat-gateway/quickstart-create-nat-gateway-v2) | Portal steps: the V2 public IP first, SKU "Standard V2" on Basics, subnet attached from the subnet side (still mentions the preview portal) | [build log 8](../infra/azure/portal-build-log.md), [nat-gateway](../notes/azure/nat-gateway.md) | 2026-11-26 |
| [Quickstart: NAT gateway (Standard)](https://learn.microsoft.com/en-us/azure/nat-gateway/quickstart-create-nat-gateway) | Standard flow: Networking tab, inline "Create a new public IP" | not cited | 2026-11-26 |
| [Manage a NAT gateway](https://learn.microsoft.com/en-us/azure/nat-gateway/manage-nat-gateway) | Subnet tab in the Create flow; associate/remove subnets later | not cited | 2026-11-26 |
| [Troubleshoot NAT gateway](https://learn.microsoft.com/en-us/troubleshoot/azure/nat-gateway/troubleshoot-nat) | Known issue: StandardV2 on empty subnets created before April 2025 | ADR-037 | 2026-11-26 |
| [Availability zone region support](https://learn.microsoft.com/en-us/azure/reliability/availability-zones-region-support) | Germany West Central has 3 zones | not cited | 2026-11-26 |
| [Azure Updates: StandardV2 GA (id 547772)](https://azure.microsoft.com/en-us/updates?id=547772) | Tried for the GA notice: the page needs JavaScript and showed nothing when fetched | not cited | 2026-11-26 |
| [Azure Updates data source: update 547772](https://www.microsoft.com/releasecommunications/api/v2/azure/547772) | "Generally Available: StandardV2 NAT Gateway ... and StandardV2 public IPs", status Launched (2026-01-22); "Terraform support coming soon" | [build log 8](../infra/azure/portal-build-log.md), [nat-gateway](../notes/azure/nat-gateway.md) | 2026-11-26 |
| [Azure regions list](https://learn.microsoft.com/en-us/azure/reliability/regions-list) | Germany West Central has 3 zones (needed for zone-redundant V2 IPs) | not cited | 2026-11-26 |
| [Virtual network traffic routing](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview) | System routes, UDRs, IP forwarding, longest prefix match | ADR-023, ADR-028, [outbound-and-private-subnets](../notes/azure/outbound-and-private-subnets.md), [vnet-subnets](../notes/azure/vnet-subnets.md) | 2026-11-24 |
| [Diagnose a VM routing problem](https://learn.microsoft.com/en-us/azure/virtual-network/diagnose-network-routing-problem) | Effective routes; same longest-prefix rule | [vnet-subnets](../notes/azure/vnet-subnets.md) | 2026-11-24 |
| [Network interface settings](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-network-interface) | NIC IP forwarding | ADR-028, [vnet-subnets](../notes/azure/vnet-subnets.md) | 2026-11-24 |
| [Name resolution for VMs](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-name-resolution-for-vms-and-role-instances) | Azure-provided DNS | ADR-029 | 2026-11-22 |
| [Private DNS overview](https://learn.microsoft.com/en-us/azure/dns/private-dns-overview) | Private zones | ADR-029 | 2026-11-22 |
| [Private DNS zone](https://learn.microsoft.com/en-us/azure/dns/private-dns-privatednszone) | Zone and VNet links | ADR-029 | 2026-11-22 |
| [Private DNS autoregistration](https://learn.microsoft.com/en-us/azure/dns/private-dns-autoregistration) | VM records created automatically | ADR-029, [network.md](architecture/network.md) | 2026-11-23 |
| [Private DNS FAQ](https://learn.microsoft.com/en-us/azure/dns/dns-faq-private) | Limits and behavior; records come from Azure DHCP | ADR-029 | 2026-11-23 |
| [Static private IP for a VM](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/virtual-networks-static-private-ip) | Portal path; "the VM ... will be restarted" (seen again on `splk-sa-01`, 2026-11-26) | ISS-016, [build log 6, 10](../infra/azure/portal-build-log.md), [add-a-vm](runbooks/add-a-vm.md) | 2026-11-23 |
| [NIC IP addresses](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/virtual-network-network-interface-addresses) | Dynamic vs static; don't set the IP in the OS | (not cited) | 2026-11-23 |

## Azure: VMs, images and sizes
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [Rocky Linux options on Azure](https://learn.microsoft.com/en-us/azure/virtual-machines/workloads/rocky-linux/rocky-linux-options) | Which Rocky images exist | ADR-024, ADR-025, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-22 |
| [Endorsed Linux distributions](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/endorsed-distros) | Rocky support status | ADR-025 | 2026-11-22 |
| [Find Marketplace images / purchase plans](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cli-ps-findimage) | `az vm image` and terms | ADR-025, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-22 |
| [Generation 2 VMs](https://learn.microsoft.com/en-us/azure/virtual-machines/generation-2) | Gen2 requirement | ADR-025 | 2026-11-22 |
| [NVMe interface: supported images](https://learn.microsoft.com/en-us/azure/virtual-machines/enable-nvme-interface) | v6/v7 need NVMe images | ADR-006, ADR-025 | 2026-11-22 |
| [NVMe overview](https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-overview) | NVMe vs SCSI; says nothing about host caching | ADR-018, ADR-039 (caching check) | 2026-11-26 |
| [Enable NVMe FAQ](https://learn.microsoft.com/en-us/azure/virtual-machines/enable-nvme-faqs) | Nothing on host caching | not cited | 2026-11-26 |
| [Accelerated networking](https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-overview) | MANA kernel table; the `azure-vm-utils` udev rule for custom images | ADR-025, ISS-016, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-24 |
| [MANA overview](https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-mana-overview) | New NIC hardware on v6; no PTP mention | ADR-025, ISS-016 | 2026-11-26 |
| [Time sync for Linux VMs](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/time-sync) | chrony `refclock PHC /dev/ptp_hyperv … stratum 2`, `makestep 1.0 -1`; use the symlink; RHEL 9/Rocky not named as preconfigured | ADR-042, [time-sync-chrony](../notes/azure/time-sync-chrony.md) | 2026-11-26 |
| [How accelerated networking works in Linux VMs](https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-how-it-works) | VF under the synthetic NIC; "IP addresses only on the synthetic interface"; data-path-switch lines are normal; `rp_filter=2` | ISS-016, ADR-034, [accelerated-networking-mana](../notes/azure/accelerated-networking-mana.md) | 2026-11-24 |
| [MANA on Linux](https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-mana-linux) | First-boot driver check; minimum kernels | ADR-025, ISS-016, [accelerated-networking-mana](../notes/azure/accelerated-networking-mana.md) | 2026-11-24 |
| [Azure VM utilities (azure-vm-utils)](https://learn.microsoft.com/azure/virtual-machines/linux/azure-virtual-machine-utilities) | `10-azure-unmanaged-sriov.rules`; Rocky 9.8+ ships it; `/dev/disk/azure/data/by-lun/<lun>` symlinks (seen on `splk-sa-01`: no `0-part1` link for data disks) | ISS-016, ADR-034, [accelerated-networking-mana](../notes/azure/accelerated-networking-mana.md), [data-disks](../notes/azure/data-disks.md), [splunk-install-rocky](runbooks/splunk-install-rocky.md) | 2026-11-26 |
| [Serial console GRUB / single-user mode](https://learn.microsoft.com/troubleshoot/azure/virtual-machines/linux/serial-console-grub-single-user-mode) | `rd.break` path (RHEL 7/8 text only) | ISS-016, [serial-console-rescue](../notes/azure/serial-console-rescue.md) | 2026-11-24 |
| [Serial console for Linux (VM docs)](https://learn.microsoft.com/azure/virtual-machines/linux/serial-console) | Login needs a password user; Trusted launch note | [serial-console-rescue](../notes/azure/serial-console-rescue.md) | 2026-11-24 |
| [VM extensions on Linux](https://learn.microsoft.com/azure/virtual-machines/extensions/features-linux) | Extensions (VMAccess, Run Command) need the agent | ISS-016 (docs check) | 2026-11-24 |
| [Trusted launch FAQ](https://learn.microsoft.com/azure/virtual-machines/trusted-launch-faq) | Nothing on GRUB editing under Secure Boot | ISS-016 (docs check) | 2026-11-24 |
| [`az vm repair` reference](https://learn.microsoft.com/cli/azure/vm/repair) | Rescue VM option; Premium SSD default | ISS-016 (rejected option) | 2026-11-24 |
| [Repair a Linux VM with vm repair](https://learn.microsoft.com/troubleshoot/azure/virtual-machines/linux/repair-linux-vm-using-azure-virtual-machine-repair-commands) | Rescue VM workflow | ISS-016 (rejected option) | 2026-11-24 |
| [Can't connect to a Linux VM (network)](https://learn.microsoft.com/troubleshoot/azure/virtual-machines/cannot-connect-linux-network) | "Remove HWADDR from ifcfg-eth0" (CentOS; not durable with cloud-init) | ISS-016 (docs check) | 2026-11-24 |
| [Azure Linux VM agent](https://learn.microsoft.com/en-us/azure/virtual-machines/extensions/agent-linux) | Agent *Ready* check | ADR-025 | 2026-11-22 |
| [Dsv6 series](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv6-series) | `gw-01`/`splk-sa-01` size; D2s_v6: 3,750 IOPS / 106 MBps uncached, 8 data disks, no local storage, caching "Supported" but no cached limits | ADR-018, ADR-026, ADR-039, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md), [data-disks](../notes/azure/data-disks.md) | 2026-11-26 |
| [Dsv7 series](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv7-series) | Second family for quota | ADR-018, ADR-026, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-22 |
| [Dsv3 series](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv3-series) | Old fallback, rejected | ADR-026 | 2026-11-22 |
| [B-series v1](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bv1-series) | End of life, not deployable | ADR-018, ADR-026, ISS-012, [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [B-series CPU credit model](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/b-series-cpu-credit-model) | Burstable credits | ADR-018 | 2026-11-21 |
| [Retirements and capacity restrictions](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions) | Which sizes are restricted | ADR-018, ADR-026, ISS-012, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-22 |
| [Size lifecycle overview](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/lifecycle-overview) | Size generations | ADR-026, [vm-images-and-sizes](../notes/azure/vm-images-and-sizes.md) | 2026-11-22 |
| [v6/v7 modernization overview](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/sizes-v6-v7-modernization-overview) | Moving to v6/v7 | ADR-026 | 2026-11-22 |
| [Run Command (action)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/run-command) | Bootstrap without SSH; uses the agent, outbound 443, root, 90 min | ADR-024, ADR-038 | 2026-11-26 |
| [Run Command (managed)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/run-command-managed) | Managed variant; `timeoutInSeconds`; portal "on the roadmap" | ADR-024 | 2026-11-26 |
| [Custom Script Extension (Linux)](https://learn.microsoft.com/en-us/azure/virtual-machines/extensions/custom-script-linux) | Points to cloud-init for every-boot scripts | not cited | 2026-11-26 |
| [Troubleshoot VM extensions](https://learn.microsoft.com/en-us/azure/virtual-machines/extensions/troubleshoot) | Agent must report Ready (Windows-scoped page) | not cited | 2026-11-26 |
| [Serial console (Linux)](https://learn.microsoft.com/en-us/troubleshoot/azure/virtual-machines/linux/serial-console-linux) | Break-glass access; needs boot diagnostics; login needs a password user (GRUB `rd.break` doesn't) | ADR-024, ADR-044, ISS-016, [serial-console-rescue](../notes/azure/serial-console-rescue.md) | 2026-11-23 |
| [Boot diagnostics](https://learn.microsoft.com/en-us/azure/virtual-machines/boot-diagnostics) | Managed storage is not billed (the 2026-11-26 Create wizard says "nominal charge"); serial log | ISS-016, [build log 6, 9](../infra/azure/portal-build-log.md) | 2026-11-23 |
| [Delete a VM and its resources](https://learn.microsoft.com/en-us/azure/virtual-machines/delete) | "Delete public IP and NIC when VM is deleted" | [build log 6](../infra/azure/portal-build-log.md) | 2026-11-23 |
| [Trusted launch](https://learn.microsoft.com/en-us/azure/virtual-machines/trusted-launch) | Default for Gen2; Secure Boot needs signed boot chain | [build log 6](../infra/azure/portal-build-log.md) | 2026-11-23 |
| [Trusted launch (portal)](https://learn.microsoft.com/en-us/azure/virtual-machines/trusted-launch-portal) | Wizard settings | (not cited) | 2026-11-23 |
| [Create a VM in the portal (Windows quickstart)](https://learn.microsoft.com/en-us/azure/virtual-machines/windows/quick-create-portal) | Auto-shutdown fields in the wizard | (not cited) | 2026-11-23 |
| [Custom data](https://learn.microsoft.com/en-us/azure/virtual-machines/custom-data) | No secrets; 64 KB; first boot only; can't be updated on single VMs; base64 | ADR-024, ADR-038, ISS-019, [cloud-init-custom-data](../notes/azure/cloud-init-custom-data.md), [add-a-vm](runbooks/add-a-vm.md) | 2026-11-26 |
| [User data](https://learn.microsoft.com/en-us/azure/virtual-machines/user-data) | Readable from IMDS, updatable; not what we use | not cited | 2026-11-26 |
| [cloud-init support for Linux VMs](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/using-cloud-init) | Failed scripts may still report provisioning success | ADR-038, [cloud-init-custom-data](../notes/azure/cloud-init-custom-data.md) | 2026-11-26 |
| [cloud-init deep dive](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cloud-init-deep-dive) | Stages; success reported after the Network stage | ADR-038 | 2026-11-26 |
| [Troubleshoot cloud-init](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cloud-init-troubleshooting) | Logs and checks; contradicts the support page on failures | ADR-038 | 2026-11-26 |
| [Tutorial: customize a VM with cloud-init](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/tutorial-automate-vm-deployment) | Example `--custom-data` usage | not cited | 2026-11-26 |
| [Create a Linux VM in the portal (quickstart)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/quick-create-portal) | Doesn't describe the Advanced › Custom data field | not cited | 2026-11-26 |
| [Expand virtual hard disks (Linux)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/expand-disks) | Auto root growth only for Ubuntu; RHEL with/without LVM is manual | ADR-039 | 2026-11-26 |
| [Red Hat images on Azure](https://learn.microsoft.com/en-us/azure/virtual-machines/workloads/redhat/redhat-images) | RAW vs LVM image SKUs (Rocky not mentioned) | not cited | 2026-11-26 |
| [Attach a data disk (portal)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/attach-disk-portal) | Partition, XFS, fstab with `UUID` and `nofail`; only says "review Host caching" | ADR-039, [data-disks](../notes/azure/data-disks.md), [splunk-install-rocky](runbooks/splunk-install-rocky.md) | 2026-11-26 |
| [Managed disk types](https://learn.microsoft.com/en-us/azure/virtual-machines/disks-types) | E6: up to 500 IOPS / 100 MB/s, burst 600 / 150 (30 min); performance plus E30+ only | ADR-039, [data-disks](../notes/azure/data-disks.md) | 2026-11-26 |
| [Disk bursting](https://learn.microsoft.com/en-us/azure/virtual-machines/disk-bursting) | Standard SSD: credit-based only, E30 and smaller, on by default, free | ADR-039, [data-disks](../notes/azure/data-disks.md) | 2026-11-26 |
| [Premium storage performance (disk caching)](https://learn.microsoft.com/en-us/azure/virtual-machines/premium-storage-performance) | "None for write-only and write-heavy disks"; cache also for Standard SSD; says data-disk default ReadOnly (2021 page) | ADR-039 | 2026-11-26 |
| [Disk performance](https://learn.microsoft.com/en-us/azure/virtual-machines/disks-performance) | Caching "not enabled" by default (contradicts the 2021 page; the portal picked Read/Write); changing it detaches and reattaches | ADR-039, [data-disks](../notes/azure/data-disks.md) | 2026-11-26 |
| [Azure Boost overview](https://learn.microsoft.com/en-us/azure/azure-boost/overview) | Lists Dsv6; storage offload incl. "cached disks", no limits | not cited | 2026-11-26 |
| [Add a disk (CLI)](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/add-disk) | Same steps via az CLI | not cited | 2026-11-26 |
| [NVMe on Linux VMs](https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-linux) | First data disk `/dev/nvme0n2` on v6 (seen on `splk-sa-01`); nothing on caching | ADR-039, [data-disks](../notes/azure/data-disks.md), [splunk-install-rocky](runbooks/splunk-install-rocky.md) | 2026-11-26 |
| [Auto-shutdown a VM](https://learn.microsoft.com/en-us/azure/virtual-machines/auto-shutdown-vm) | Safety net; says "shutting down", not deallocate | ADR-027, ISS-017, [azure-environment.md](azure-environment.md) | 2026-11-24 |
| [DevTest Labs auto-shutdown](https://learn.microsoft.com/en-us/azure/devtest-labs/devtest-lab-auto-shutdown) | Notification options; changes within 30 min before the **old** time apply the next day | ADR-027, ISS-017 | 2026-11-24 |
| [DevTest Labs REST: global schedules, create or update](https://learn.microsoft.com/en-us/rest/api/dtl/global-schedules/create-or-update?view=rest-dtl-2018-09-15) · [update](https://learn.microsoft.com/en-us/rest/api/dtl/global-schedules/update?view=rest-dtl-2018-09-15) | Schedule fields; PATCH changes tags only | ISS-017 | 2026-11-24 |
| [ARM: Microsoft.DevTestLab/schedules](https://learn.microsoft.com/en-us/azure/templates/microsoft.devtestlab/schedules) | Same field descriptions; no trigger tolerance | ISS-017 | 2026-11-24 |
| [Q&A 680735: auto-shutdown time update](https://learn.microsoft.com/en-us/answers/questions/680735/vm-auto-shut-down-time-update-doesnt-take-affect-i) | Moderator answer, not official docs: applies the 30-min rule to a VM | ISS-017 | 2026-11-24 |
| [Start/Stop VMs v2 (archived)](https://learn.microsoft.com/en-us/previous-versions/azure/functions/start-stop-vms/overview) | Rejected option | ADR-027 | 2026-11-22 |
| [`az vm` reference](https://learn.microsoft.com/en-us/cli/azure/vm) | `deallocate`, `list -d`; `create --private-ip-address` (recreate option); `auto-shutdown --time` is UTC; `--custom-data` | ADR-027, ADR-038, ISS-016, ISS-017 | 2026-11-26 |
| [CAF resource abbreviations](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations) | Naming prefixes | ADR-022 | 2026-11-21 |
| [Azure tags](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/tag-resources) | Tag rules | ISS-010 | to verify |
| [Azure CLI `--query`](https://learn.microsoft.com/cli/azure/query-azure-cli) | JMESPath in `az` | ISS-013 | to verify |

## Tailscale and WireGuard
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [Subnet routers (KB 1019)](https://tailscale.com/kb/1019/subnets) | How `gw-01` works; routes under Machines › Subnets; firewalld masquerade | ADR-012, ADR-017, ADR-024, ADR-028, ADR-032, [network.md](architecture/network.md), [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md), [tailscale-subnet-router](../notes/linux/tailscale-subnet-router.md) | 2026-11-24 |
| [Tailscale on an Azure Linux VM (KB 1142)](https://tailscale.com/kb/1142/cloud-azure-linux) | Install steps on Azure; no UDR or NIC IP forwarding | ADR-012, ADR-024, ADR-028, ADR-029, [network.md](architecture/network.md), [tailscale-subnet-router](../notes/linux/tailscale-subnet-router.md) | 2026-11-24 |
| [Azure reference architecture (KB 1314)](https://tailscale.com/kb/1314/azure-reference-architecture) | Patterns for Azure | ADR-012, ADR-024, [network.md](architecture/network.md), [azure-environment.md](azure-environment.md) | 2026-11-21 |
| [Azure reference architecture (docs path)](https://tailscale.com/docs/reference/reference-architectures/azure) | Probably the same page at its newer path (to verify); no UDR for 100.64.0.0/10 | ADR-023, ADR-029, [outbound-and-private-subnets](../notes/azure/outbound-and-private-subnets.md) | 2026-11-24 |
| [Firewall ports (KB 1082)](https://tailscale.com/kb/1082/firewall-ports) | 443, 3478/UDP, 41641/UDP | ADR-012, ADR-023, ADR-024, [network.md](architecture/network.md) | 2026-11-21 |
| [Connection types (KB 1257)](https://tailscale.com/kb/1257/connection-types) | Direct vs relayed (DERP) | ADR-023 | 2026-11-21 |
| [Hard NAT issues](https://tailscale.com/docs/reference/troubleshooting/network-configuration/hard-nat-issues) | Why a NAT gateway forces relays | ADR-023 | 2026-11-21 |
| [Auth keys (KB 1085)](https://tailscale.com/kb/1085/auth-keys) | One-off tagged key; 1–90 days | ADR-024, ADR-032, [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Tags (KB 1068)](https://tailscale.com/kb/1068/tags) | `tagOwners`; tagged devices lose user identity | ADR-032, [network.md](architecture/network.md), [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Key expiry (KB 1028)](https://tailscale.com/kb/1028/key-expiry) | Off by default for tagged devices | ADR-032, [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Ephemeral nodes (KB 1111)](https://tailscale.com/kb/1111/ephemeral-nodes) | Removed 30–60 min after last activity | ADR-032, [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Policy syntax (KB 1337)](https://tailscale.com/kb/1337/policy-syntax) | `tagOwners`, `autoApprovers`, `tests` | ADR-032, ISS-015, [network.md](architecture/network.md), [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Grants (KB 1324)](https://tailscale.com/kb/1324/grants) | Preferred over legacy ACLs | ADR-032, [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [Grants syntax (KB 1538)](https://tailscale.com/kb/1538/grants-syntax) | `ip` field, CIDR `dst`, `autogroup:self` | ADR-032, [network.md](architecture/network.md), [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [ACLs (KB 1018)](https://tailscale.com/kb/1018/acls) | Default allow-all; no `acls` section = allow-all | ADR-032, [tailscale-tailnet-policy](../notes/linux/tailscale-tailnet-policy.md) | 2026-11-23 |
| [ACL samples (KB 1192)](https://tailscale.com/kb/1192/acl-samples) | Default policy example | (not cited) | 2026-11-23 |
| [Tailscale SSH (KB 1193)](https://tailscale.com/kb/1193/tailscale-ssh) | Removing the `ssh` section disables it | ADR-032 | 2026-11-23 |
| [Grants examples](https://tailscale.com/docs/reference/examples/grants) | Grants-only policies | (not cited) | 2026-11-23 |
| [ACL policy examples](https://tailscale.com/docs/reference/examples/acls) | Legacy syntax examples | (not cited) | 2026-11-23 |
| [Access control](https://tailscale.com/docs/features/access-control) | Overview | (not cited) | 2026-11-23 |
| [Device visibility (KB 1087)](https://tailscale.com/kb/1087/device-visibility) | Who sees which devices | (not cited) | 2026-11-23 |
| [Install on Linux (KB 1031)](https://tailscale.com/kb/1031/install-linux) | Install script covers RHEL derivatives | (not cited) | 2026-11-23 |
| [Tailscale package repos](https://pkgs.tailscale.com/stable/) | `rhel/9` dnf repo | [gw-01-bootstrap.sh](../infra/tailscale/gw-01-bootstrap.sh) | 2026-11-23 |
| [Tailscale pricing](https://tailscale.com/pricing) | Personal plan: 6 users, 50 tagged resources | (not cited) | 2026-11-23 |
| [Site-to-site (KB 1214)](https://tailscale.com/kb/1214/site-to-site) · [docs path](https://tailscale.com/docs/features/site-to-site) | SNAT off, for later; generic return-route advice | ADR-028, [tailscale-subnet-router](../notes/linux/tailscale-subnet-router.md) | 2026-11-24 |
| [WireGuard protocol](https://www.wireguard.com/protocol/) | What Tailscale is built on | ADR-024 | 2026-11-21 |

## Rocky Linux
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [Migration to new Azure images](https://docs.rockylinux.org/guides/cloud/migration-to-new-azure-images/) | Publisher `resf` | ADR-006, ADR-025 | 2026-11-22 |
| [Rocky Linux keys](https://rockylinux.org/keys/) · [GPG key info](https://rockylinux.org/resources/gpg-key-info) | Fingerprint of the Rocky 9 release key that dnf imported | [journal 07](journal/2026-11-24-07-phase1-lab-scripts-autoshutdown-test.md) | 2026-11-24 |
| [Rocky 9 kiwi cloud build file](https://git.resf.org/sig_core/rocky-kiwi-descriptions/raw/branch/r9/cloud/cloud.xml) | What is in the `9-base` image | ADR-025 | 2026-11-22 |
| [Red Hat Bugzilla 1990786](https://bugzilla.redhat.com/show_bug.cgi?id=1990786) | Same bug on RHEL 9.0: failed VF rename discards `NM_UNMANAGED`; workaround: remove `60-net.rules` | ISS-016, ADR-034, [accelerated-networking-mana](../notes/azure/accelerated-networking-mana.md) | 2026-11-24 |
| [Red Hat Bugzilla 2144898](https://bugzilla.redhat.com/show_bug.cgi?id=2144898) | cloud-init rewrites the network config on every boot on Azure | ADR-034 | 2026-11-24 |
| [Red Hat Bugzilla 2057917](https://bugzilla.redhat.com/show_bug.cgi?id=2057917) | `60-net.rules` installed by default on RHEL 9 | ISS-016 (docs check) | 2026-11-24 |
| [Red Hat Bugzilla 1875485](https://bugzilla.redhat.com/show_bug.cgi?id=1875485) · [1851279](https://bugzilla.redhat.com/show_bug.cgi?id=1851279) | `rename_device` called deprecated / "historic" (RHEL 8) | ISS-016 (docs check) | 2026-11-24 |
| [CentOS Stream 9 initscripts spec](https://gitlab.com/redhat/centos-stream/rpms/initscripts/-/raw/c9s/initscripts.spec) | `initscripts` requires `initscripts-rename-device` | ISS-016, ADR-034 | 2026-11-24 |
| [CentOS Stream 9 NetworkManager spec](https://gitlab.com/redhat/centos-stream/rpms/NetworkManager/-/raw/c9s/NetworkManager.spec) · [00-server.conf](https://gitlab.com/redhat/centos-stream/rpms/NetworkManager/-/raw/c9s/00-server.conf) | `NetworkManager-config-server`: `no-auto-default=*` | ISS-016 (rejected option) | 2026-11-24 |
| [Red Hat KB 894763](https://access.redhat.com/node/894763) | config-server package default on servers | ISS-016 (docs check) | 2026-11-24 |
| [Red Hat KB 7049127](https://access.redhat.com/node/7049127) | Related Azure KB; resolution subscriber-only | none | 2026-11-24 (partial) |

## Linux: kernel, systemd, chrony, TuneD, firewalld
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [Kernel: transparent hugepages (5.14)](https://www.kernel.org/doc/html/v5.14/admin-guide/mm/transhuge.html) · [current](https://docs.kernel.org/admin-guide/mm/transhuge.html) | Boot argument sets only `enabled`; changes affect future allocations; khugepaged stops at `never`; `defrag` values; `MADV_COLLAPSE` (current doc) | ADR-041, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [systemd.unit(5), 252](https://www.freedesktop.org/software/systemd/man/252/systemd.unit.html) | `RequiresMountsFor=` (Requires + After; reverse order at stop); drop-ins parsed after the unit | ADR-040, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [systemd.mount(5), 252](https://www.freedesktop.org/software/systemd/man/252/systemd.mount.html) | `nofail` = only wanted by `local-fs.target`; `x-systemd.required-by=` / `x-systemd.before=` | ADR-040 | 2026-11-26 |
| [systemd.exec(5), 252](https://www.freedesktop.org/software/systemd/man/252/systemd.exec.html) | `Limit*`; no PAM session without `PAMName=` | ADR-040 | 2026-11-26 |
| [systemd-system.conf(5), 252](https://www.freedesktop.org/software/systemd/man/252/systemd-system.conf.html) | `DefaultLimit*`; `DefaultTasksMax` 15% upstream (RHEL 9 shows 80%) | ADR-040 | 2026-11-26 |
| [systemd.resource-control(5), 252](https://www.freedesktop.org/software/systemd/man/252/systemd.resource-control.html) | `TasksMax` | ADR-040 | 2026-11-26 |
| [systemctl(1), 252](https://www.freedesktop.org/software/systemd/man/252/systemctl.html) | `systemctl edit` reloads; `--full` copies the unit instead of a drop-in | ADR-040 | 2026-11-26 |
| [tmpfiles.d(5), 252](https://www.freedesktop.org/software/systemd/man/252/tmpfiles.d.html) · [systemd-tmpfiles(8)](https://www.freedesktop.org/software/systemd/man/252/systemd-tmpfiles.html) | Type `w` writes if the file exists; `--create` applies it; `/etc` overrides `/usr/lib` | ADR-041, [splunk-os-prep](../notes/linux/splunk-os-prep.md) | 2026-11-26 |
| [systemd.service(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.service.html) · [systemd.special(7)](https://www.freedesktop.org/software/systemd/man/252/systemd.special.html) · [bootup(7)](https://www.freedesktop.org/software/systemd/man/252/bootup.html), 252 | Services with default dependencies start after `sysinit.target` | ADR-041 | 2026-11-26 |
| [systemd v252 source: systemd-tmpfiles-setup.service](https://raw.githubusercontent.com/systemd/systemd/v252/units/systemd-tmpfiles-setup.service) | `Before=sysinit.target`; `--create --remove --boot` (code, not docs) | ADR-041 | 2026-11-26 |
| [TuneD manual](https://tuned-project.org/docs/manual.html) · [vm plugin source](https://github.com/redhat-performance/tuned/blob/master/tuned/plugins/plugin_vm.py) | THP options; TuneD ignores its `enabled` value when the kernel line sets one | ADR-041 | 2026-11-26 |
| [chrony.conf(5), 4.8](https://chrony-project.org/doc/4.8/chrony.conf.html) · [chronyc(1)](https://chrony-project.org/doc/4.8/chronyc.html) | `makestep` limit (negative = no limit); "step … only on boot" caution; `#*` meaning | ADR-042, [time-sync-chrony](../notes/azure/time-sync-chrony.md) | 2026-11-26 |
| [firewalld documentation](https://firewalld.org/documentation/) | Not opened yet | ADR-044, [firewalld](../notes/linux/firewalld.md) | to verify |

## Claude Code
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [Memory](https://code.claude.com/docs/en/memory) | CLAUDE.md, imports, rules | ADR-020 | 2026-11-21 |
| [Skills](https://code.claude.com/docs/en/skills) | Session skills | ADR-020 | 2026-11-21 |
| [Subagents](https://code.claude.com/docs/en/sub-agents) | `docs-verifier` | ADR-020 | 2026-11-21 |
| [Permissions](https://code.claude.com/docs/en/permissions) | Allow/ask/deny rules | ADR-020, ADR-030, ADR-031, ISS-008, ISS-009 | 2026-11-22 |
| [Settings](https://code.claude.com/docs/en/settings) | Precedence, workspace trust | ADR-030 | 2026-11-24 |
| [Settings reference](https://code.claude.com/docs/en/settings-reference) | `cleanupPeriodDays` (page only partly read) | not cited | 2026-11-24 |
| [Data usage](https://code.claude.com/docs/en/data-usage) | Local transcripts kept 30 days (`cleanupPeriodDays`), images included; retention at Anthropic | ADR-033 | 2026-11-24 |
| [Sandboxing](https://code.claude.com/docs/en/sandboxing) | The only hard boundary (Phase 6) | ADR-030, ISS-008 | 2026-11-22 |
| [Security](https://code.claude.com/docs/en/security) | Untrusted content | ADR-030 | 2026-11-22 |

## Other tools
| Page | Why we read it | Cited in | Checked |
|---|---|---|---|
| [git CLI conventions (gitcli)](https://git-scm.com/docs/gitcli) | Abbreviated long options | ISS-009 | to verify |
| [gitignore](https://git-scm.com/docs/gitignore) | `dir/*` + `!` exception; can't re-include inside an excluded dir | ADR-033 | 2026-11-24 |
| [git add](https://git-scm.com/docs/git-add) | `-f` adds ignored files | ADR-033 | 2026-11-24 |
| [githooks](https://git-scm.com/docs/githooks) | pre-commit aborts the commit on non-zero exit; `core.hooksPath` | ADR-033 | 2026-11-24 |
| [git commit](https://git-scm.com/docs/git-commit) | `--no-verify` skips pre-commit and commit-msg hooks | ADR-033 | 2026-11-24 |
| [udev(7), systemd 252](https://www.freedesktop.org/software/systemd/man/252/udev.html) | `/etc` overrides `/usr/lib`; a `/dev/null` symlink disables a rules file | ISS-016, ADR-034, [accelerated-networking-mana](../notes/azure/accelerated-networking-mana.md) | 2026-11-24 |
| [systemd.link(5), systemd 252](https://www.freedesktop.org/software/systemd/man/252/systemd.link.html) | Renaming to kernel names like `eth0` is "dangerous" | ISS-016 (docs check) | 2026-11-24 |
| [systemd v252 source: udev-event.c](https://raw.githubusercontent.com/systemd/systemd/v252/src/udev/udev-event.c) · [udevd.c](https://raw.githubusercontent.com/systemd/systemd/v252/src/udev/udevd.c) | Rename error returns before the udev DB update (code, not docs) | ISS-016 | 2026-11-24 |
| [NetworkManager.conf](https://networkmanager.dev/docs/api/latest/NetworkManager.conf.html) | `driver:` device spec, `no-auto-default`, `[device] managed` | ISS-016 (rejected option) | 2026-11-24 (unversioned) |
| [cloud-init 24.4: Azure datasource](https://docs.cloud-init.io/en/24.4/reference/datasources/azure.html) · [latest](https://docs.cloud-init.io/en/latest/reference/datasources/azure.html) | Network config applied per boot; MAC (+ driver) matching; custom data vs user data both set = undefined | ISS-016 | 2026-11-26 |
| [cloud-init: modules](https://docs.cloud-init.io/en/latest/reference/modules.html) | `bootcmd` always/very early; `runcmd` once per instance; `write_files` has no symlink key | ADR-038 | 2026-11-26 (latest, 26.2) |
| [cloud-init: boot stages](https://docs.cloud-init.io/en/latest/explanation/boot.html) · [first boot](https://docs.cloud-init.io/en/latest/explanation/first_boot.html) | `scripts_user` runs in Final, late in boot | ADR-038 | 2026-11-26 |
| [cloud-init: CLI](https://docs.cloud-init.io/en/latest/reference/cli.html) · [debugging](https://docs.cloud-init.io/en/latest/howto/debugging.html) | `cloud-init status --long`, logs, `schema --system` | ADR-038 | 2026-11-26 |
| [cloud-init: events](https://docs.cloud-init.io/en/latest/explanation/events.html) · [network config](https://docs.cloud-init.io/en/latest/reference/network-config.html) | Update events; renderers | ISS-016 (docs check) | 2026-11-24 |
| [git config](https://git-scm.com/docs/git-config) | `core.hooksPath` may be relative | not cited | 2026-11-24 |
| [gitattributes](https://git-scm.com/docs/gitattributes) | Binary detection, "Binary files differ" | ADR-033 | 2026-11-24 |
| [JMESPath built-in functions](https://jmespath.org/specification.html#built-in-functions) | No `to_lower()` | ISS-013 | to verify |
| [ripgrep guide](https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md) | `--pre` runs programs | ADR-031 | to verify |
| [GNU sed manual](https://www.gnu.org/software/sed/manual/sed.html) | `e` command runs programs | ADR-031 | to verify |
