# Decisions (ADR log)

Architecture Decision Records for the lab. New entries use [`docs/templates/adr.md`](templates/adr.md) (or `/log-decision`).
IDs are sequential and never renumbered. Changing a decision means writing a new ADR and marking the old one *Superseded*.
Source URLs were opened and checked on 2026-11-21 unless marked otherwise.

| ID | Title | Date | Status | Phase |
|---|---|---|---|---|
| [ADR-001](#adr-001-platform-azure-vms-on-demand-hybrid-log-sources) | Platform: Azure VMs on demand, hybrid log sources | 2026-11-20 | Accepted | 0 |
| [ADR-002](#adr-002-region-germany-west-central-single-region-and-vnet) | Region: Germany West Central, single region and VNet | 2026-11-20 | Accepted | 0 |
| [ADR-003](#adr-003-subscription-academy-sponsored-subscription) | Subscription: academy-sponsored subscription | 2026-11-20 | Accepted | 0 |
| [ADR-004](#adr-004-vcpu-quota-33-regional-10-per-vm-family) | vCPU quota: 33 regional, 10 per VM family | 2026-11-21 | Accepted | 0 |
| [ADR-005](#adr-005-splunk-version-splunk-enterprise-106) | Splunk version: Splunk Enterprise 10.6 | 2026-11-20 | Accepted | 0 |
| [ADR-006](#adr-006-os-rocky-linux-9-official-image) | OS: Rocky Linux 9 official image | 2026-11-20 | Accepted | 0 |
| [ADR-007](#adr-007-license-splunk-developer-license-on-the-license-manager) | License: Splunk Developer license on the License Manager | 2026-11-20 | Accepted | 0 |
| [ADR-008](#adr-008-scope-core-splunk-enterprise-only) | Scope: core Splunk Enterprise only | 2026-11-20 | Accepted | 0 |
| [ADR-009](#adr-009-phased-build-simplest-first) | Phased build, simplest first | 2026-11-20 | Accepted | 0 |
| [ADR-010](#adr-010-infrastructure-method-portal-first-then-terraform) | Infrastructure method: portal first, then Terraform | 2026-11-20 | Accepted | 0 |
| [ADR-011](#adr-011-network-one-vnet-subnet-per-tier-nsg-per-subnet) | Network: one VNet, subnet per tier, NSG per subnet | 2026-11-20 | Accepted | 0 |
| [ADR-012](#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes) | Remote access: Tailscale subnet router, no public IPs on Splunk nodes | 2026-11-20 | Accepted | 0 |
| [ADR-013](#adr-013-management-tier-two-vms-with-split-roles) | Management tier: two VMs with split roles | 2026-11-20 | Accepted | 0 |
| [ADR-014](#adr-014-search-tier-one-search-head-then-a-3-member-shc) | Search tier: one search head, then a 3-member SHC | 2026-11-20 | Accepted | 0 |
| [ADR-015](#adr-015-indexing-tier-three-identical-indexer-peers) | Indexing tier: three identical indexer peers | 2026-11-20 | Accepted | 0 |
| [ADR-016](#adr-016-ingest-tier-one-heavy-forwarder) | Ingest tier: one heavy forwarder | 2026-11-20 | Accepted | 0 |
| [ADR-017](#adr-017-endpoints-mostly-local-vmware-and-vps) | Endpoints: mostly local VMware and VPS | 2026-11-20 | Accepted | 0 |
| [ADR-018](#adr-018-vm-sizing-per-role) | VM sizing per role | 2026-11-20 | Superseded by ADR-026 | 0 |
| [ADR-019](#adr-019-repository-private-now-public-later) | Repository: private now, public later | 2026-11-20 | Accepted | 0 |
| [ADR-020](#adr-020-documentation-and-memory-system) | Documentation and memory system | 2026-11-21 | Accepted | 0 |
| [ADR-021](#adr-021-learning-approach) | Learning approach | 2026-11-20 | Accepted | 0 |
| [ADR-022](#adr-022-naming-tagging-address-plan-and-admin-user) | Naming, tagging, address plan and admin user | 2026-11-21 | Accepted | 1 |
| [ADR-023](#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01) | Outbound internet: NAT gateway for Splunk subnets, public IP on gw-01 | 2026-11-21 | Accepted | 1 |
| [ADR-024](#adr-024-nsg-baseline-and-gw-01-inbound-access) | NSG baseline and gw-01 inbound access | 2026-11-21 | Accepted | 1 |
| [ADR-025](#adr-025-rocky-linux-9-image-resf-9-base-gen2) | Rocky Linux 9 image: resf 9-base (Gen2) | 2026-11-22 | Accepted | 1 |
| [ADR-026](#adr-026-vm-sizes-current-generation-only) | VM sizes: current generation only | 2026-11-22 | Accepted | 1 |
| [ADR-027](#adr-027-stopping-lab-vms-deallocate-script-plus-auto-shutdown-safety-net) | Stopping lab VMs: deallocate script plus auto-shutdown safety net | 2026-11-22 | Accepted | 1 |
| [ADR-028](#adr-028-tailscale-subnet-router-keeps-snat-on-revisit-in-phase-3) | Tailscale subnet router keeps SNAT on (revisit in Phase 3) | 2026-11-22 | Accepted | 1 |
| [ADR-029](#adr-029-dns-azure-private-dns-zone-splunklabinternal-with-autoregistration) | DNS: Azure Private DNS zone splunklab.internal with autoregistration | 2026-11-22 | Accepted | 1 |
| [ADR-030](#adr-030-claude-code-permissions-read-only-lookups-and-official-docs-without-prompts) | Claude Code permissions: read-only lookups and official docs without prompts | 2026-11-22 | Superseded by ADR-031 | 1 |
| [ADR-031](#adr-031-claude-code-permissions-interpreters-prompt-exact-hosts-where-customers-own-subdomains) | Claude Code permissions: interpreters prompt; exact hosts where customers own subdomains | 2026-11-22 | Accepted | 1 |
| [ADR-032](#adr-032-tailnet-policy-tagged-subnet-router-least-privilege-grants-auto-approved-routes) | Tailnet policy: tagged subnet router, least-privilege grants, auto-approved routes | 2026-11-23 | Accepted | 1 |
| [ADR-033](#adr-033-screenshots-raw-ones-stay-local-cleaned-copies-in-docsimages-leak-check-blocks-images-elsewhere) | Screenshots: raw ones stay local, cleaned copies in docs/images, leak check blocks images elsewhere | 2026-11-24 | Accepted | 1 |
| [ADR-034](#adr-034-rocky-linux-9-on-accelerated-networking-mask-60-netrules-before-the-second-boot) | Rocky Linux 9 on accelerated networking: mask 60-net.rules before the second boot | 2026-11-24 | Accepted | 1 |
| [ADR-035](#adr-035-lab-start-checks-guests-over-ssh-plus-vm-agent-status) | lab-start checks guests over SSH plus VM agent status | 2026-11-24 | Accepted | 1 |
| [ADR-036](#adr-036-standalone-splunk-throwaway-splk-sa-01-in-snet-search) | Standalone Splunk: throwaway splk-sa-01 in snet-search | 2026-11-26 | Accepted | 2 |
| [ADR-037](#adr-037-nat-gateway-sku-standardv2) | NAT gateway SKU: StandardV2 | 2026-11-26 | Accepted | 2 |
| [ADR-038](#adr-038-applying-the-adr-034-mask-at-vm-creation-cloud-init-bootcmd-in-custom-data) | Applying the ADR-034 mask at VM creation: cloud-init bootcmd in custom data | 2026-11-26 | Accepted | 2 |
| [ADR-039](#adr-039-splunk-vm-disk-layout-one-data-disk-mounted-at-optsplunk) | Splunk VM disk layout: one data disk mounted at /opt/splunk | 2026-11-26 | Accepted | 2 |
| [ADR-040](#adr-040-splunkdservice-customizations-one-systemd-drop-in) | Splunkd.service customizations: one systemd drop-in | 2026-11-26 | Accepted | 2 |
| [ADR-041](#adr-041-thp-off-via-systemd-tmpfiles) | THP off via systemd-tmpfiles | 2026-11-26 | Accepted | 2 |
| [ADR-042](#adr-042-time-sync-keep-the-phc-refclock-allow-clock-steps-at-any-time) | Time sync: keep the PHC refclock, allow clock steps at any time | 2026-11-26 | Accepted | 2 |
| [ADR-043](#adr-043-splunk-service-account-system-user-with-home-optsplunk) | Splunk service account: system user with home /opt/splunk | 2026-11-26 | Accepted | 2 |
| [ADR-044](#adr-044-host-firewall-firewalld-on-every-splunk-node-zone-trimmed-to-ssh) | Host firewall: firewalld on every Splunk node, zone trimmed to ssh | 2026-11-26 | Accepted | 2 |
| [ADR-045](#adr-045-firewalld-one-custom-service-file-per-splunk-port-role) | firewalld: one custom service file per Splunk port role | 2026-11-27 | Accepted | 2 |
| [ADR-046](#adr-046-splunk-web-http-for-the-first-login-https-as-the-first-lab_-app) | Splunk Web: HTTP for the first login, HTTPS as the first lab_ app | 2026-11-27 | Accepted | 2 |
| [ADR-047](#adr-047-directly-installed-apps-repo-directory-splunkapps) | Directly installed apps: repo directory splunk/apps/ | 2026-11-28 | Accepted | 2 |
| [ADR-048](#adr-048-lab_-apps-ship-settings-in-default-local-stays-out-of-the-repo) | lab_ apps ship settings in default/; local/ stays out of the repo | 2026-11-28 | Accepted | 2 |
| [ADR-049](#adr-049-session-prep-files-and-a-phase-progress-table-at-session-start-and-end) | Session prep files and a phase progress table at session start and end | 2026-11-28 | Accepted | 2 |

---

## ADR-001: Platform: Azure VMs on demand, hybrid log sources

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
A distributed Splunk lab needs ~10 VMs at full size. The laptop (32 GB RAM) already runs a GOAD-Light AD lab in
VMware Workstation. An Azure subscription is available, and learning Azure is itself a goal.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: All on the laptop (VMware) | No cloud cost | Not enough RAM for Splunk + GOAD; no Azure learning |
| B: Azure VMs, run only while working; log sources stay local/VPS | Laptop stays free; learn Azure; pay only while running | Must manage start/stop and cost; hybrid networking needed |
| C: Azure VMs running 24/7 | Simplest operations | Highest cost for no learning benefit |

### Decision
**B.** Splunk runs on Azure VMs that are started only while working and **deallocated** otherwise. Some log
sources stay on local VMware (GOAD) and the VPS.

### Consequences
- Start/stop scripts by tag (Phase 1). Always **deallocate**: an OS shutdown leaves the VM "Stopped (allocated)", which is still billed.
- Disks keep billing while they exist; quota counts deallocated VMs (ADR-004).
- Hybrid connectivity is required (ADR-012).

### Sources
- Azure VM states and billing: <https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing>

### Related
- ADR-004, ADR-012, ADR-017

---

## ADR-002: Region: Germany West Central, single region and VNet

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The region must be close to the user and allowed for the subscription. Germany North is not available to it.
Clustering across regions (Splunk multisite) is out of scope for this lab.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Germany West Central, one VNet | Closest allowed region; simple network; low latency between all nodes | No regional redundancy (irrelevant for a lab) |
| B: Multiple regions | Could teach multisite clustering | More cost, more complexity, needs VNet peering; overengineering now |

### Decision
**A.** Everything in **Germany West Central** (`germanywestcentral`), in a single VNet.

### Consequences
- Indexer and search head clusters are single-site.
- Every az command uses `--location germanywestcentral` where a location is needed.

### Sources
- n/a (subscription availability checked in the portal by Samir).

### Related
- ADR-011

---

## ADR-003: Subscription: academy-sponsored subscription

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The academy provides an Azure subscription named **"Samir"** with the **Owner** role (with a condition that blocks
assigning certain roles). It sits under an academy management group that assigns policies. The subscription
administrator approved using it for this lab.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Academy subscription | No personal cost; approved | Policy limits (VM sizes, disks, VPN Gateway denied) |
| B: Personal pay-as-you-go | No policy limits | Personal cost; no real benefit for learning |

### Decision
**A.** Use the "Samir" subscription within its policies.

### Consequences
- Design within the policies listed in [`azure-environment.md`](azure-environment.md): 2 vCPU / 8 GB max, Standard SSD only, no VPN Gateway.
- Always target it explicitly: `--subscription "Samir"`; check the portal Subscription filter (ISS-001, ISS-007).
- No subscription or tenant IDs in the repo.

### Sources
- Policy assignments as seen in Portal › Policy › Assignments (2026-11-20).

### Related
- ADR-004, ADR-012, ADR-018, ISS-001, ISS-002, ISS-007

---

## ADR-004: vCPU quota: 33 regional, 10 per VM family

- **Date:** 2026-11-21 · **Status:** Accepted · **Phase:** 0

### Context
The full lab needs ~19 vCPUs (Phase 5). Total Regional vCPUs was 10. VM-family quotas are 10 each (Dsv6, Dsv7,
BS, DSv3, …); DSv5 and DASv5 are 0.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Stay at 10 | No request | Can't go beyond Phase 3 |
| B: Raise regional to 33 | Covers Phase 5 (~19) plus headroom for cloud endpoints | Needs approval |

### Decision
**B.** Regional vCPUs raised **10 → 33** (self-submitted after the admin's OK; approved 2026-11-21). Family quotas stay at 10 each.

### Consequences
- Each family fits at most 5 two-vCPU VMs. Spreading roles across families (Dsv6 indexers, Dsv7 search heads, BS
  for mostly-idle roles) is what makes the full lab fit (ADR-018).
- **Deallocated VMs still count** toward quota (ISS-004). Plan by VMs that *exist*; see [`architecture/sizing.md`](architecture/sizing.md).
- Quota costs nothing; only resources do.

### Sources
- Azure vCPU quotas: <https://learn.microsoft.com/en-us/azure/virtual-machines/quotas>:
  *"Quota is calculated based on the total number of cores in use both allocated and deallocated."*

### Related
- ADR-018, ISS-004, ISS-005

---

## ADR-005: Splunk version: Splunk Enterprise 10.6

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The current release is Splunk Enterprise 10.6 (released 2026-09-30). The Udemy course and much exam-prep material show 9.x.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: 10.6 | Learn the current platform (what a work redeploy would use) | Course UI/behavior differs; less community material |
| B: 9.4.x to match the course | Matches screenshots | Learning an older platform; would need upgrading later |

### Decision
**A.** Splunk Enterprise **10.6** on all full Splunk instances.

### Consequences
- **10.x docs live only on help.splunk.com.** Verify version-specific behavior there, not on docs.splunk.com (≤ 9.4.x).
- 10.6 changes to keep in mind:
  - **KV store is backed by PostgreSQL**. The KV store port setting (default 8191) still exists, and newer KV store
    versions also use extra local ports (5432–5435, 6432, 8008, 2379, 2380). Verify which need firewall openings in Phases 2/5.
  - **Four-segment version format** (e.g. 10.6.0.5).
  - In 10.x the deployment server is called **agent management**, and its clients **agents**.
- **Universal Forwarder version:** Splunk's 10.6 *What's new* says *"Splunk recommends that customers do not upgrade
  their Universal Forwarders to version 10.6.0."* TODO (phase 2): choose the UF version (later 10.6.x or an earlier supported line) and record it.
- The License Manager must run the same or a later version than its peers (ADR-007).

### Sources
- What's new in 10.6: <https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/whats-new>
- KV store administration: <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-the-app-key-value-store>

### Related
- ADR-007, ADR-013

---

## ADR-006: OS: Rocky Linux 9 official image

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Splunk needs a supported 64-bit Linux. Samir holds RHCSA. RHEL images on Azure carry a license surcharge, and some third-party
Rocky images on the Marketplace are paid.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Rocky Linux 9, official RESF image | RHEL-compatible (uses RHCSA skills); free | Verify Gen2/NVMe support for v6/v7 sizes |
| B: RHEL 9 | Commercially supported | Image surcharge |
| C: Ubuntu LTS | Huge community | Less overlap with RHCSA; differs from typical enterprise Splunk hosts |

### Decision
**A.** **Rocky Linux 9** from the official publisher **`resf`** (Rocky Enterprise Software Foundation).
Avoid paid third-party Rocky images.

### Consequences
- Dsv6/Dsv7 sizes require **Generation 2** images and the **NVMe** disk controller. Microsoft's NVMe image list includes
  Rocky Linux 9.6. URN recorded in [ADR-025](#adr-025-rocky-linux-9-image-resf-9-base-gen2):
  `resf:rockylinux-x86_64:9-base` (Gen2, SCSI + NVMe). D2s_v3 is no longer a fallback (ADR-026).
- Clarified 2026-11-22: "official" means **Rocky's own build** (RESF). Microsoft's *Azure-endorsed* Rocky publisher is
  CIQ; the CIQ images were considered in ADR-025.
- SELinux enforcing and firewalld are on by default. Plan the Splunk ports in firewalld as well as in the NSGs.
  (Corrected 2026-11-26 in ADR-044: the RESF Azure image doesn't ship firewalld; it is installed on every Splunk node.)
- Marketplace listing details (title, price, Gen2) could not be fetched automatically; confirm in the portal.

### Sources
- Rocky Linux: migration to new Azure images (publisher `resf`): <https://docs.rockylinux.org/guides/cloud/migration-to-new-azure-images/>
- Azure NVMe interface: supported images: <https://learn.microsoft.com/en-us/azure/virtual-machines/enable-nvme-interface>
- Splunk 10.6 system requirements: <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises>

### Related
- ADR-018

---

## ADR-007: License: Splunk Developer license on the License Manager

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Distributed features need an Enterprise license. The free license and the trial don't support a distributed
deployment long-term. Samir has a Splunk Developer license, valid for 3+ more months.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Developer license on one License Manager, all others as peers | Free; 10 GB/day is far above lab ingest; teaches licensing | Must renew every 6 months |
| B: Trial on each instance | No request needed | Expires; not distributed-friendly |

### Decision
**A.** Install the Developer license **only on the License Manager**. Every other instance becomes a **license peer**.
The license file is **never committed** (stored in gitignored `secrets/`).

### Consequences
- Phase 2: license on the standalone instance first. Phase 3: move it to `splk-mgmt-02` (LM) and configure peers.
- The License Manager must be on the **same or a later version** than its peers.
- Renewal: request one week before expiry; track the expiry date in `CLAUDE.local.md`.

### Sources
- Types of Splunk Enterprise licenses (Developer: 10 GB/day, 6 months, renewal): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configure-splunk-licenses/types-of-splunk-enterprise-licenses>
- Configure a license manager: <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configure-splunk-licenses/configure-a-license-manager>
- Developer license sign-up: <https://dev.splunk.com/enterprise/dev_license/>

### Related
- ADR-013, ADR-005

---

## ADR-008: Scope: core Splunk Enterprise only

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Earlier plans included Enterprise Security, SOAR, UBA and ITSI. The goals are platform administration and SPLK-1003.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Core Splunk Enterprise only | Focus; fits the quota; no extra entitlements | No premium-app experience in this lab |
| B: Add ES/SOAR/UBA/ITSI | Broader | Needs separate entitlements and much bigger hardware; dilutes focus |

### Decision
**A.** Core Splunk Enterprise only. ES, SOAR, UBA and ITSI are out of scope for now.

### Consequences
- Could be revisited after Phase 6 (e.g. ES Admin path), with its own ADR.

### Sources
- n/a

### Related
- ADR-009

---

## ADR-009: Phased build, simplest first

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Building the full topology on day one hides how each component works and makes troubleshooting hard. Most SPLK-1003
topics are single-instance or simple distributed topics; clustering is not in the blueprint.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Phases: foundations → standalone → distributed → indexer cluster → SHC → hardening/IaC | Each step builds understanding; matches exam coverage; quota grows gradually | Some rework (e.g. moving the license) |
| B: Full topology first | Faster to "done" | Overwhelming; poor learning |

### Decision
**A.** Phased build ([roadmap](roadmap.md)), never the full topology on day one.

### Consequences
- Phases 2–3 cover almost all SPLK-1003 sections. Phases 4–5 (clustering) are SPLK-2002 territory but important for real work.

### Sources
- SPLK-1003 blueprint: <https://www.splunk.com/en_us/pdfs/training/splunk-test-blueprint-enterprise-admin.pdf>
- Splunk Validated Architectures: <https://help.splunk.com/en/data-management/splunk-validated-architectures>

### Related
- ADR-008, ADR-013, ADR-014, ADR-015, ADR-021

---

## ADR-010: Infrastructure method: portal first, then Terraform

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Samir is new to Azure. Infrastructure as code is important for reproducibility and for the portfolio.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Portal first (documenting every setting), Terraform rebuild in Phase 6 | Learn what each setting means; the build log becomes the IaC spec | Manual work first |
| B: Terraform from day one | Reproducible immediately | Abstracts away the learning; harder debugging for a beginner |
| C: az CLI only | Scriptable | Neither as visual as the portal nor as declarative as Terraform |

### Decision
**A.** Build in the **portal first**, logging every setting in [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md).
Rebuild with **Terraform** in Phase 6. az CLI for read-only checks and ops scripts.

### Consequences
- The portal build log must be complete enough to translate into Terraform.
- Note: the portal and newer API versions create **private subnets by default**. Terraform must set `defaultOutboundAccess` explicitly (see `azure-environment.md`).

### Sources
- Default outbound access: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access>

### Related
- ADR-011, ADR-022

---

## ADR-011: Network: one VNet, subnet per tier, NSG per subnet

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The lab should show realistic segmentation without overengineering. Azure NSGs have default rules, including
**AllowVNetInBound (priority 65000)**, which allows all traffic within the VNet (and anything the `VirtualNetwork` service tag covers).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: One flat subnet | Simplest | No segmentation to learn from |
| B: One subnet per tier, one NSG per subnet, explicit rules | Realistic; teaches Splunk port flows | More rules to maintain |
| C: Multiple VNets with peering | Closer to hub-spoke enterprise designs | Overengineering for a lab |

### Decision
**B.** One VNet `10.10.0.0/16`, **one subnet per tier**, **one NSG per subnet** with **explicit allow rules plus an explicit
deny** for intra-VNet traffic. Static private IPs for every Splunk node. Address plan and names: ADR-022.

### Consequences
- Segmentation only becomes real with explicit deny rules above the default AllowVNetInBound (65000).
- The `VirtualNetwork` service tag also covers peered/connected ranges and **UDR prefixes**. A UDR for the tailnet
  (100.64.0.0/10) would become part of "VirtualNetwork". Account for that in rule design.
- Azure reserves 5 IPs per subnet (.0–.3 and the last address). The /24s are oversized but readable.
- NSG rule matrix is filled in during Phase 1 in [`architecture/network.md`](architecture/network.md).

### Sources
- NSG overview (default rules): <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview>
- Service tags (`VirtualNetwork`): <https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview>
- VNet FAQ (reserved addresses): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq>

### Related
- ADR-012, ADR-022

---

## ADR-012: Remote access: Tailscale subnet router, no public IPs on Splunk nodes

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
We need laptop → lab access (SSH, Splunk Web) and hybrid connectivity (local VMware lab and VPS → Azure) without
exposing Splunk nodes. Azure VPN Gateway is **denied by policy** for students and would bill hourly anyway.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Public IPs + NSG allow-lists | Simple | Exposes Splunk; IP allow-list maintenance |
| B: Azure Bastion | Managed SSH/RDP | Only covers admin access, not hybrid log flows; extra cost |
| C: Azure VPN Gateway | Native | **Denied by policy**; hourly cost |
| D: Tailscale subnet router VM (`gw-01`) advertising 10.10.0.0/16 | Quick, free tier, works through NAT, covers laptop, VMware lab and VPS | Third-party dependency; one router = single point of failure |
| E: Plain WireGuard by hand | Maximum learning | Slower to set up; manual key/route management |

### Decision
**D.** **No public IPs on Splunk nodes.** A Tailscale **subnet router** VM `gw-01` advertises `10.10.0.0/16`. The laptop,
the VMware lab and the VPS join the tailnet. Plain WireGuard could be a later exercise.

### Consequences
- **SNAT is on by default:** *"Tailscale uses source network address translation (SNAT)"*, so traffic *"appears to come from the router itself"*.
  - Fine for SSH, Splunk Web and S2S.
  - For **syslog from remote devices**, the HF would see `gw-01`'s IP as the source. Options:
    - `--snat-subnet-routes=false` (Linux only) + a return route for 100.64.0.0/10 to `gw-01` (Azure UDR + NIC IP forwarding, our inference)
    - Tailscale directly on the HF
  - Decide in Phase 1/3.
- `gw-01` itself needs **outbound internet** (Tailscale control plane, DERP). Only outbound TCP 443 and UDP 3478 are needed.
  Inbound UDP 41641 is optional (direct connections).
- An Azure **NAT gateway is a "hard NAT"**: Tailscale then uses DERP relays (works, slower). This affects the
  outbound-access decision (Phase 1).
- Linux sysctl IP forwarding (`net.ipv4.ip_forward = 1`) is required on `gw-01`.
- Tailscale's Azure guide also advertises `168.63.129.16/32` and uses split DNS for `internal.cloudapp.net`. Evaluate this together with the DNS decision.

### Sources
- Azure VPN Gateway (hourly cost): <https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways>
- Tailscale subnet routers: <https://tailscale.com/kb/1019/subnets>
- Tailscale on Azure Linux VMs: <https://tailscale.com/kb/1142/cloud-azure-linux>
- Tailscale Azure reference architecture: <https://tailscale.com/kb/1314/azure-reference-architecture>
- Tailscale firewall ports: <https://tailscale.com/kb/1082/firewall-ports>

### Related
- ADR-011, ADR-016, ADR-017, ADR-018

---

## ADR-013: Management tier: two VMs with split roles

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Management roles: Cluster Manager (CM), SHC Deployer, Deployment Server (DS; **"agent management"** in 10.x),
Monitoring Console (MC), License Manager (LM). Splunk 10.6 colocation rules:
- Agent management (DS) may host the LM, MC or SHC deployer **only if it has 50 or fewer agents**.
- *"Don't collocate agent management and an indexer cluster manager node under any circumstances."*
- The deployer *"must run on a separate instance from any cluster member"*. It *"might"* share the CM's instance,
  *"depends on the manager's load"*.
- MC: never on an SHC member or a production search head; a DS with < 50 clients or the LM is acceptable.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: 4–5 dedicated management VMs | Cleanest separation | More quota/cost; teaches nothing extra at lab scale |
| B: 2 VMs: `mgmt-01` = CM + Deployer; `mgmt-02` = DS + MC + LM | Follows the colocation rules; `mgmt-02` can exist in Phase 3 before `mgmt-01` | Colocation must be re-checked if load grows |
| C: 1 VM for everything | Cheapest | Violates the DS + CM rule |

### Decision
**B.** `splk-mgmt-01` = **Cluster Manager + SHC Deployer**. `splk-mgmt-02` = **Deployment Server (agent management) +
Monitoring Console + License Manager**.

### Consequences
- The DS stays under 50 agents (the lab has ~10).
- The DS manages **UFs and the HF only**. **Never** use it to push to indexer peers (the CM's job) or SHC members (the Deployer's job).
- The MC on `mgmt-02` must not run unrelated searches.

### Sources
- Plan an agent management deployment (≤ 50 agents; never with CM; not for peers/SHC members): <https://help.splunk.com/en/splunk-enterprise/administer/update-your-deployment/10.6/configure-the-agent-management-system/plan-a-deployment>
- Components that help to manage your deployment (colocation table): <https://help.splunk.com/en/splunk-enterprise/administer/distributed-deployment-manual/10.6/overview-of-splunk-enterprise-distributed-deployments/components-that-help-to-manage-your-deployment>
- SHC system requirements (deployer placement): <https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/system-requirements-and-other-deployment-considerations-for-search-head-clusters>
- Use the deployer to distribute apps: <https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/update-search-head-cluster-members/use-the-deployer-to-distribute-apps-and-configuration-updates>
- Which instance should host the monitoring console: <https://help.splunk.com/en/splunk-enterprise/administer/monitor/10.6/configure-the-monitoring-console/which-instance-should-host-the-console>

### Related
- ADR-007, ADR-014, ADR-015, ADR-018

---

## ADR-014: Search tier: one search head, then a 3-member SHC

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
High-availability search head clustering needs a captain elected by majority. Splunk: *"For high availability search,
you must deploy at least three members."* *"A two-member cluster is not an inherently stable topology."*

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: 1 standalone SH, later a 3-member SHC + Deployer | Learn distributed search first, then SHC properly | 2 more VMs in Phase 5 |
| B: 2 search heads | Cheaper | Can't form a proper HA SHC |

### Decision
**A.** `splk-sh-01` in Phase 3; grow to a **3-member SHC** (`sh-01..03`) with the Deployer on `mgmt-01` in Phase 5.

### Consequences
- Choose and document the SHC replication port in Phase 5.
- Verify KV store behavior in an SHC on 10.6 (PostgreSQL backend).

### Sources
- SHC system requirements: <https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/system-requirements-and-other-deployment-considerations-for-search-head-clusters>
- Deploy a single-member SHC (on two-member instability): <https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/deploy-a-single-member-search-head-cluster>

### Related
- ADR-013, ADR-018

---

## ADR-015: Indexing tier: three identical indexer peers

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
An indexer cluster replicates buckets across peers. Splunk's `server.conf` defaults are `replication_factor = 3` and
`search_factor = 2`. Homogeneous peers are best practice.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: 3 identical peers | Supports the default RF=3/SF=2; realistic failure drills | 6 vCPUs in one family |
| B: 2 peers | Cheaper | RF/SF max 2; less to learn about fixups |

### Decision
**A.** `splk-idx-01..03`, identical hardware (ADR-018), each with a **separate data disk** for index storage.
`idx-01` exists from Phase 3; `idx-02/03` join in Phase 4. RF/SF decided in Phase 4.

### Consequences
- Keep free-space headroom. Indexing pauses when free disk space falls below **`minFreeSpace`** (in **server.conf**
  `[diskUsage]`, default 5000 MB).

### Sources
- server.conf spec (`[clustering]` RF/SF defaults; `[diskUsage]` minFreeSpace): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/server.conf>
- Splunk Validated Architectures: <https://help.splunk.com/en/data-management/splunk-validated-architectures>

### Related
- ADR-018

---

## ADR-016: Ingest tier: one heavy forwarder

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Some sources need a full Splunk instance in front of the indexers: syslog, APIs/modular inputs, HEC. Splunk 10.6:
*"For Syslog, the best practice is to use a syslog server, such as syslog-ng or Splunk Connect for Syslog"*, and
*"use TCP… whenever possible."*

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: 1 HF (`splk-hf-01`), a syslog server in front of it | Covers syslog/API/HEC; follows syslog best practice | Single point for those sources (fine for a lab) |
| B: Splunk listening on 514 directly | Simple | Not best practice (restarts lose data; privileged port) |
| C: 2 HFs | Redundancy | Extra VM; not needed yet |

### Decision
**A.** One heavy forwarder, maybe a second later. Syslog goes through a **syslog server**, not Splunk listening on 514.
The specific approach (SC4S vs syslog-ng/rsyslog writing to files that the HF monitors) is decided in Phase 3.

### Consequences
- Open decisions (Phase 3): syslog approach, HEC location (HF vs indexers).
- Remote syslog over Tailscale is affected by subnet-router SNAT (ADR-012).

### Sources
- Get data from network sources (10.6): <https://help.splunk.com/en/splunk-enterprise/get-started/get-data-in/10.6/get-data-from-network-sources>
- Splunk Connect for Syslog: <https://splunk.github.io/splunk-connect-for-syslog/main/>

### Related
- ADR-012, ADR-017

---

## ADR-017: Endpoints: mostly local VMware and VPS

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
Log sources are needed: Windows AD (GOAD DC01/DC02/SRV02), Linux, maybe a firewall. The local VMware lab and a VPS
already exist. Azure quota is better spent on Splunk nodes.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Mostly local VMware + VPS over Tailscale; small optional cloud endpoints | Saves quota; realistic hybrid forwarding | Depends on the laptop being on |
| B: All endpoints in Azure | Always available | Quota and cost |

### Decision
**A.** Endpoints are mostly local (GOAD, other Windows/Linux VMs, maybe a firewall) and the VPS, forwarding over Tailscale.
Optional small cloud endpoints in `snet-endpoints` (Linux B1s, Windows B2s), subject to the B-series check (ADR-018).

### Consequences
- UFs on remote endpoints send to the indexers through `gw-01`. Size `gw-01` and watch its throughput.

### Sources
- Tailscale subnet routers: <https://tailscale.com/kb/1019/subnets>

### Related
- ADR-012, ADR-016, ADR-018

---

## ADR-018: VM sizing per role

- **Date:** 2026-11-20 · **Status:** Superseded by ADR-026 (2026-11-22: B-series v1 is not deployable on this
  subscription; see [ADR-026](#adr-026-vm-sizes-current-generation-only)) · **Phase:** 0

### Context
Policy allows only `b1s, b1ms, b2s, b2ms, d2s_v3, b1ls, d2s_v5, d2as_v5, d2s_v6, d2s_v7` (max 2 vCPU / 8 GB).
Family quotas are 10 each (DSv5/DASv5 = 0), and the regional quota is 33.

Splunk reference hardware is far above this:
- Minimum indexer: 12 physical cores / 24 vCPU, 12 GB RAM.
- Mid-range indexer: 48 vCPU / 64 GB.
- Minimum search head: 32 vCPU / 12 GB.

But sizing is driven by ingest volume and search concurrency, and the lab ingests < 1 GB/day with one user.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Steady-load roles on non-burstable D-series, mostly-idle roles on burstable B-series, spread across families | Fits family quotas; cheap | B-series lifecycle risk (below) |
| B: Everything on D2s_v3 | One family, SCSI (no NVMe concerns) | DSv3 quota 10 → only 5 VMs |

### Decision
**A.**
| Role | Size | Family |
|---|---|---|
| Indexers `idx-01..03` | **D2s_v6** (2 vCPU / 8 GiB, no temp disk, NVMe, Gen2) | Dsv6 (6 of 10) |
| Search heads `sh-01..03` | **D2s_v7** (2 vCPU / 8 GiB, NVMe-only images, Gen2) | Dsv7 (6 of 10) |
| `mgmt-01`, `mgmt-02`, `hf-01` | **B2ms** (2 vCPU / 8 GiB, burstable) | BS |
| `gw-01` | **B1s** (1 GiB) preferred over **B1ls** (0.5 GiB; `dnf` on Rocky 9 likely struggles). Decide in Phase 1 | BS |
| Optional cloud endpoints | Linux B1s, Windows B2s | BS |

**Standard SSD only.** A separate data disk for index storage on indexers.

### Consequences
- **Risk: B-series v1 is End of Life** (retiring 2028-11-15). Since July 2026 capacity restrictions apply:
  *"New subscriptions can't deploy the affected VM series"*, and existing subscriptions get no additional quota. The
  policy allows only v1 B sizes.
  - Test deployability: done 2026-11-22, not deployable (ISS-012), so this ADR was superseded by ADR-026.
  - **Fallback:** D2s_v3 for `mgmt-01/02`, `hf-01` and `gw-01` (DSv3 family: 8 of 10). The Phase 5 total stays ≈ 20 of 33 regional vCPUs,
    but costs more (D2s_v3 is non-burstable, and `gw-01` would get 8 GiB).
- Watch search concurrency in the MC (≈ 1 core per concurrent search). A 2-vCPU search head runs very few concurrent searches.
- Burstable B-series throttle to baseline once CPU credits run out (B2ms baseline 30%). Fine for idle management roles;
  watch the HF under load.
- Per-phase quota math: [`architecture/sizing.md`](architecture/sizing.md).

### Sources
- Splunk reference hardware (10.6): <https://help.splunk.com/en/splunk-enterprise/get-started/deployment-capacity-manual/10.6/performance-reference/reference-hardware>
- Dsv6 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv6-series>
- Dsv7 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv7-series>
- NVMe overview: <https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-overview>
- B-series v1: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bv1-series>
- B-series CPU credit model: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/b-series-cpu-credit-model>
- Retirements and capacity restrictions: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions>

### Related
- ADR-004, ADR-006, ADR-013, ADR-014, ADR-015

---

## ADR-019: Repository: private now, public later

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The repo documents the build as a portfolio piece but will contain lab details while work is in progress.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Private now, public later, public-safe from day one | Safe to publish at any time; no history rewrite needed | Discipline required on every commit |
| B: Private, clean up before publishing | Less discipline now | Secrets in history are hard to remove; risky |

### Decision
**A.** GitHub repo `splunk-enterprise-on-azure`, **private now, public later**, public-safe from day one.

### Consequences
- Public-safe rules: [`.claude/rules/security-and-secrets.md`](../.claude/rules/security-and-secrets.md); leak check via pre-commit hook.
- Choose an open-source license before publishing (Phase 6).

### Sources
- n/a

### Related
- ADR-020

---

## ADR-020: Documentation and memory system

- **Date:** 2026-11-21 · **Status:** Accepted · **Phase:** 0

### Context
This is a long-running project across many sessions, with and without Claude. Claude Code's auto memory is machine-local,
so the repo must be the source of truth for project state.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Repo docs (status, journal, ADRs, issues, notes, roadmap) + concise CLAUDE.md + rules/skills | Portable, reviewable, public portfolio value | Must be kept current (session-end ritual) |
| B: Rely on Claude's auto memory | Zero effort | Machine-local, invisible, not a portfolio |

### Decision
**A.**
- `CLAUDE.md`: concise; imports `docs/status.md`.
- `.claude/rules/`: two always-on rules (mentoring, security) and path-scoped rules for docs/notes, splunk, infra/scripts.
- `.claude/skills/`: `session-start`, `session-end`, `log-decision`, `log-issue`, `write-note`.
- `.claude/agents/docs-verifier.md`: read-only doc verification.
- `.claude/settings.json`: allow/ask/deny permissions.
- `docs/`: status (living), roadmap, decisions, issues, journal, architecture, exam map, templates.
- `notes/`: lookup cards.

### Consequences
- `/session-start` and `/session-end` keep the system current; status.md is replaced, not appended.
- Keep always-loaded context small: CLAUDE.md, status.md and the two always-on rules (target ≈ 200 lines total).

### Sources
- Claude Code memory (CLAUDE.md, imports, rules): <https://code.claude.com/docs/en/memory>
- Claude Code skills: <https://code.claude.com/docs/en/skills>
- Claude Code subagents: <https://code.claude.com/docs/en/sub-agents>
- Claude Code permissions: <https://code.claude.com/docs/en/permissions>

### Related
- ADR-019, ADR-021

---

## ADR-021: Learning approach

- **Date:** 2026-11-20 · **Status:** Accepted · **Phase:** 0

### Context
The goal is deep understanding of Splunk administration (and Azure basics), with SPLK-1003 as a side effect.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: Mentored, docs-first, hands-on, lookup notes, phases without dates | Real understanding; reusable notes; no time pressure on depth | Slower than exam cramming |
| B: Exam-focused cramming | Faster certification | Shallow; doesn't serve the work goal |

### Decision
**A.** As encoded in [`.claude/rules/mentoring.md`](../.claude/rules/mentoring.md):
- explain the why
- docs first, briefly, then practice
- never assume; verify
- best practice without overengineering
- lookup notes instead of memorization
- phases and milestones, no calendar
- keep the memory system current
- public-safe
- explicit OK for destructive/cost actions
- reply in Samir's language, repo files in English

### Consequences
- Notes are drafted by Claude and reviewed by Samir.
- Coverage is balanced beyond the exam's needs.

### Sources
- n/a

### Related
- ADR-009, ADR-020

---

## ADR-022: Naming, tagging, address plan and admin user

- **Date:** 2026-11-21 · **Status:** Accepted (confirmed by Samir 2026-11-21) · **Phase:** 1

### Context
Names, tags and IPs are hard to change after resources exist. Microsoft's Cloud Adoption Framework (CAF) publishes
resource abbreviations: `rg`, `vnet`, `snet`, `nsg`, `vm`, `nic`, `pip`, `osdisk`, `disk`, `rt`, `ng` (NAT gateway);
private DNS zones have no abbreviation (use the DNS domain name).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: CAF-style names, one RG, tags on everything, static IPs per tier plan | Readable; one lifecycle (delete one RG = clean slate) | Long-ish names |
| B: Ad-hoc names | Faster | Confusing later; harder Terraform mapping |

### Decision
- **Resource group:** `rg-splunklab-gwc` (one RG: same lifecycle for everything).
- **Network:** VNet `vnet-splunklab-gwc`; subnets `snet-<tier>`; NSGs `nsg-<tier>`.
- **Outbound (ADR-023):** NAT gateway `ng-splunklab-gwc` with public IP `pip-ng-splunklab-gwc`; `gw-01`'s public IP `pip-gw-01`.
- **VMs:** hostname = Azure VM name: `splk-mgmt-01/02`, `splk-idx-01..03`, `splk-sh-01..03`, `splk-hf-01`, `gw-01`
  (Phase 2 standalone: `splk-sa-01`, throwaway: decided in [ADR-036](#adr-036-standalone-splunk-throwaway-splk-sa-01-in-snet-search)).
- **Tags on every resource:** `owner=samir`, `project=splunk-lab`, `env=lab`, `role=<role>` (Azure policy adds `created-on`).
  For non-VM resources (clarified 2026-11-21): `role=shared` for the RG, `role=network` for VNet, NSGs, NAT gateway and its IP.
- **Address plan:** see [`architecture/network.md`](architecture/network.md#address-plan).
- **Linux admin user:** `labadmin`, SSH key auth only (`~/.ssh/splunk-lab`). Splunk runs as a dedicated `splunk` user.
  Since 9.1 the UF installs as `splunkfwd` on Linux (when systemd ≥ 219).
- **DNS names:** decided with the DNS ADR in Phase 1. Avoid `.local`.

### Consequences
- Scripts select VMs by tag `project=splunk-lab`.
- Accepted 2026-11-21, including the outbound resource names added for ADR-023.

### Sources
- CAF resource abbreviations: <https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations>
- UF install on *nix (splunkfwd user): <https://help.splunk.com/en/splunk-enterprise/forward-and-process-data/universal-forwarder-manual/10.6/install-the-universal-forwarder/install-a-nix-universal-forwarder>

### Related
- ADR-010, ADR-011, ADR-012

---

## ADR-023: Outbound internet: NAT gateway for Splunk subnets, public IP on gw-01

- **Date:** 2026-11-21 · **Status:** Accepted · **Phase:** 1

### Context
- Since the portal switched to API versions released after 2026-03-31, new VNets have **private subnets**
  (`defaultOutboundAccess = false`). VMs have no internet until an explicit method is added.
- Every VM needs outbound (`dnf`, Splunk downloads). `gw-01` needs it for Tailscale (TCP 443, UDP 3478);
  without it there is no access to the lab at all ([ADR-012](#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes)).
- ADR-012: no public IPs on Splunk nodes.
- Prices (Azure Retail Prices API, checked 2026-11-21, before data charges):
  - NAT gateway: $0.045/h + $0.045/GB processed (listed under region "Global"); StandardV2 costs the same.
  - Standard static public IPv4 (germanywestcentral): $0.005/h.
  - Both bill **while they exist**, even when every VM is deallocated. A NAT gateway needs its own public IP.
- Tailscale: a NAT gateway is a hard NAT (relayed DERP connections). Tailscale's Azure reference architecture puts
  subnet routers in public subnets with a public IP.
- Cost is not a constraint here (Samir, 2026-11-21): prefer the vendor-recommended, reliable option.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| A: NAT gateway on all subnets, including `snet-access` | Managed, Microsoft-recommended; zero public IPs on VMs | Tailscale relayed via DERP (subnet routers suffer most); ~$36.50/month |
| B: Public IP on `gw-01`; `gw-01` as NAT for all subnets (UDR 0.0.0.0/0, IP forwarding, masquerade) | ~$3.65/month; direct Tailscale; routing practice | Home-made NAT: all outbound depends on one small VM we maintain |
| C: NAT gateway for the Splunk subnets + Standard public IP on `gw-01` (no NAT gateway on `snet-access`) | Follows both Microsoft and Tailscale guidance; Splunk outbound independent of `gw-01`; direct Tailscale | ~$40.15/month, 24/7; one public IP on a VM (strict NSG needed) |
| D: Standard load balancer outbound rules | Documented method | Overkill for a lab |

### Decision
**C.**
- One NAT gateway (+ its public IP) associated with `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`
  (and `snet-endpoints` if used). Names per [ADR-022](#adr-022-naming-tagging-address-plan-and-admin-user).
- `gw-01` gets a Standard static public IP. `snet-access` has **no** NAT gateway.
- `nsg-access`: no inbound from the internet except, optionally, UDP 41641 (Tailscale direct connections;
  decide at the `gw-01` build). SSH only through the tailnet.

### Consequences
- Fixed cost ~$40/month while these resources exist (+ $0.045/GB through the NAT gateway, small at lab volumes).
  The budget alert must account for it. For long breaks, the NAT gateway and IPs can be deleted.
- Precedence to remember: a NAT gateway overrides a VM's own public IP, and a 0.0.0.0/0 UDR to an appliance
  overrides a NAT gateway. Keep `snet-access` free of a NAT gateway, and don't add 0.0.0.0/0 UDRs to Splunk subnets.
  (A 100.64.0.0/10 UDR for the SNAT question in ADR-012 is unaffected.)
- Subnets stay private (default). Attach the NAT gateway before the first VM in a subnet. Changing a subnet's
  private setting only reaches existing VMs after deallocation.
- `gw-01` remains the single point of failure for **access** (ADR-012), but not for Splunk outbound.
- NAT gateway SKU: **StandardV2**, decided in [ADR-037](#adr-037-nat-gateway-sku-standardv2) (2026-11-26;
  supported in Germany West Central, needs a StandardV2 public IP, no in-place upgrade).
- Terraform (Phase 6): set `defaultOutboundAccess` explicitly ([ADR-010](#adr-010-infrastructure-method-portal-first-then-terraform)).

### Sources (verified 2026-11-21)
- Default outbound access: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access>
- NAT gateway overview: <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview>
- VNet traffic routing (UDRs, IP forwarding): <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview>
- NAT gateway pricing: <https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/>
- IP address pricing: <https://azure.microsoft.com/en-us/pricing/details/ip-addresses/>
- Azure Retail Prices API (public, no login), queries used:
  ```bash
  # laptop (WSL): NAT gateway prices (listed under armRegionName "Global")
  curl -sG https://prices.azure.com/api/retail/prices \
    --data-urlencode "\$filter=contains(productName, 'NAT Gateway')" \
    | jq -r '.Items[]|[.armRegionName,.skuName,.meterName,.unitOfMeasure,.retailPrice]|@tsv'
  # laptop (WSL): public IP prices in Germany West Central
  curl -sG https://prices.azure.com/api/retail/prices \
    --data-urlencode "\$filter=armRegionName eq 'germanywestcentral' and serviceName eq 'Virtual Network' and contains(productName, 'IP Addresses')" \
    | jq -r '.Items[]|[.skuName,.meterName,.type,.retailPrice]|@tsv'
  ```
- Tailscale Azure reference architecture: <https://tailscale.com/docs/reference/reference-architectures/azure>
- Tailscale connection types: <https://tailscale.com/kb/1257/connection-types>
- Tailscale firewall ports: <https://tailscale.com/kb/1082/firewall-ports>
- Tailscale hard NAT issues: <https://tailscale.com/docs/reference/troubleshooting/network-configuration/hard-nat-issues>

### Related
- ADRs: ADR-010, ADR-011, ADR-012, ADR-018, ADR-022

---

## ADR-024: NSG baseline and gw-01 inbound access

- **Date:** 2026-11-21 · **Status:** Accepted · **Phase:** 1

### Context
- [ADR-011](#adr-011-network-one-vnet-subnet-per-tier-nsg-per-subnet): one NSG per subnet.
  [ADR-012](#adr-012-remote-access-tailscale-subnet-router-no-public-ips-on-splunk-nodes): access only through the
  Tailscale subnet router `gw-01`. [ADR-023](#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01):
  `gw-01` has a Standard static public IP; the Splunk subnets get a NAT gateway in Phase 2.
- Default NSG rules allow all traffic between subnets: `AllowVnetInBound` (65000) matches before `DenyAllInbound`
  (65500), and every subnet is in the `VirtualNetwork` service tag. Custom priorities 100–4096; the first match wins.
- NSGs are stateful. Inbound, the subnet NSG is evaluated before a NIC NSG; the same order applies to traffic between
  VMs in the same subnet. Microsoft advises against NSGs on both the subnet and the NIC.
- A Standard public IP is closed to inbound traffic until an NSG allows it. Inbound rules see traffic after the public
  IP is translated to the private IP.
- An NSG only sees the outer packets of the Tailscale tunnel (WireGuard over UDP, or DERP over a TCP 443 connection
  `gw-01` opened outbound). SSH to `gw-01` over the tailnet never appears as TCP 22.
- Linux subnet routers SNAT by default: traffic *"appears to come from the router itself"*, so the Splunk subnets see
  `10.10.5.10` as the source.
- Tailscale: inbound UDP 41641 is optional (KB 1082); the Azure guide suggests allowing it (KB 1142); the reference
  architecture puts subnet routers on public IPs *"to ensure direct connections"* (KB 1314). WireGuard documents that
  it does not respond to unauthenticated packets; Tailscale's KB doesn't state this for its own traffic on that port.
- `gw-01` has no Tailscale on first boot. Run Command and the serial console reach a VM without any inbound network
  connection.

### Options considered
| Topic | Option | Pros | Cons |
|---|---|---|---|
| Traffic inside the VNet | **A: custom Deny VirtualNetwork inbound at 4000 + explicit allows** | Real segmentation; every flow documented | Each Splunk flow must be added per phase, including flows within a subnet |
| | B: Azure defaults only | Nothing to maintain | NSGs block nothing inside the VNet |
| UDP 41641 on `nsg-access` | **A: allow from `Internet` to 10.10.5.10** | Direct connections even behind hard NATs; uses the public IP from ADR-023 | One UDP port open to the internet |
| | B: no inbound rule | No inbound exposure | NAT traversal, DERP relay as fallback: slower, harder to troubleshoot |
| | C: closed first, open if relayed | Decided on evidence | Extra test cycle; decision stays open |
| `gw-01` bootstrap | **A: Run Command** | No inbound port; works with key-only `labadmin` (ADR-022); scriptable | Non-interactive: the Tailscale login needs an auth key; needs the Azure VM agent |
| | B: Serial console | Interactive; break-glass path | Needs boot diagnostics and a password user; typed text ends up in boot diagnostics logs |
| | C: cloud-init custom data | Fully automatic; fits Terraform | Auth key in custom data (Microsoft: "advise *not* to store sensitive data") |
| | D: temporary SSH from the home IP | Familiar | TCP 22 open to the internet; contradicts ADR-023 |
| SSH source in Splunk NSGs | **A: 10.10.5.10/32** | Least privilege; matches SNAT | Edit every NSG if `gw-01`'s IP changes or a second router is added |
| | B: `snet-access` 10.10.5.0/24 | Survives a router rebuild/HA | Any future VM in `snet-access` gets SSH to every Splunk node |
| | C: application security group | Rules follow the NIC, not the IP | One more resource for one VM |
| Outbound | **A: Azure defaults** | `dnf`, Splunk downloads, Tailscale, Run Command work | No egress control yet |
| | B: allow only 80/443 + Tailscale | Fewer protocols out | More rules; silent breakage; ports only (CDN IPs can't be pinned) |

### Decision
- NSGs at **subnet level only**, no NIC NSGs (VM wizard: *NIC network security group* = **None**).
- Priority bands: **100–199** admin access from `gw-01` · **200–3999** Splunk flows, added per phase ·
  **4000** `Deny-VNet-Inbound`.
- Custom inbound rules only; no custom outbound rules:

| NSG | Pri | Source | Destination | Port/Proto | Action | Name |
|---|---|---|---|---|---|---|
| `nsg-access` | 100 | `Internet` | 10.10.5.10 | UDP 41641 | Allow | `Allow-Tailscale-Direct-In` |
| `nsg-access` | 4000 | VirtualNetwork | VirtualNetwork | Any | Deny | `Deny-VNet-Inbound` |
| `nsg-mgmt` / `-idx` / `-search` / `-ingest` | 100 | 10.10.5.10 | own subnet CIDR | TCP 22 | Allow | `Allow-SSH-From-Gw` |
| (same) | 110 | 10.10.5.10 | own subnet CIDR | ICMP | Allow | `Allow-ICMP-From-Gw` |
| (same) | 4000 | VirtualNetwork | VirtualNetwork | Any | Deny | `Deny-VNet-Inbound` |

- `gw-01` is bootstrapped with **Run Command**. No inbound SSH from the internet, at any time.

### Consequences
- A Splunk flow works only once it has an explicit allow, including traffic **within** a subnet (e.g. Phase 4 indexer
  replication). If one is missing, the symptom is a timeout, not a refused connection.
- The SSH/ICMP rules depend on SNAT. If SNAT is turned off (open question in `network.md`), the source becomes
  100.64.0.0/10 and these rules change. A UDR for 100.64.0.0/10 would also put tailnet addresses into the
  `VirtualNetwork` tag (and so under the Deny at 4000).
- Run Command:
  - `tailscale up` needs a **tagged, one-off, short-lived auth key**. Treat it as a secret and never put it in the repo or in a
    file Claude reads.
  - Action Run Command has no protected parameters (managed Run Command does).
  - Output is the last 4,096 bytes; 90 minutes maximum; needs outbound 443 to return the results.
- To check at the `gw-01` build:
  - VM agent status is **Ready** before relying on Run Command. No doc confirms the agent is in the Rocky image.
    Fallback: serial console.
  - Confirm the image publisher: Microsoft's Rocky page lists CIQ; [ADR-006](#adr-006-os-rocky-linux-9-official-image)
    says the official RESF image.
- `snet-access` stays free of a NAT gateway (KB 1314: Azure NAT Gateway is a *"Hard NAT"*), as in ADR-023.
- firewalld on each host must open the same ports. Egress filtering is revisited in Phase 6. (The RESF Azure image
  doesn't ship firewalld: installed on every Splunk node per ADR-044.)
- The portal shows two ⚠ warnings on `Deny-VNet-Inbound` (AzureLoadBalancer, VNet access). Decided at build time
  (2026-11-21) to keep the rule set as is: only load balancer health probes are affected and the lab has no load
  balancer. Details: [`network.md`](architecture/network.md#nsg-rule-matrix).

### Sources (verified 2026-11-21)
- NSG overview: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview>
- How NSGs filter traffic: <https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works>
- Service tags: <https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview>
- Public IP addresses: <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses>
- Run Command (action): <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/run-command>
- Run Command (managed): <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/run-command-managed>
- Serial console (Linux): <https://learn.microsoft.com/en-us/troubleshoot/azure/virtual-machines/linux/serial-console-linux>
- Custom data: <https://learn.microsoft.com/en-us/azure/virtual-machines/custom-data>
- Rocky Linux on Azure: <https://learn.microsoft.com/en-us/azure/virtual-machines/workloads/rocky-linux/rocky-linux-options>
- Tailscale firewall ports (KB 1082): <https://tailscale.com/kb/1082/firewall-ports>
- Tailscale on an Azure Linux VM (KB 1142): <https://tailscale.com/kb/1142/cloud-azure-linux>
- Tailscale Azure reference architecture (KB 1314): <https://tailscale.com/kb/1314/azure-reference-architecture>
- Tailscale subnet routers (KB 1019): <https://tailscale.com/kb/1019/subnets>
- Tailscale auth keys (KB 1085): <https://tailscale.com/kb/1085/auth-keys>
- WireGuard protocol: <https://www.wireguard.com/protocol/>

### Related
- ADRs: ADR-006, ADR-011, ADR-012, ADR-022, ADR-023

---

## ADR-025: Rocky Linux 9 image: resf 9-base (Gen2)

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1

### Context
- [ADR-006](#adr-006-os-rocky-linux-9-official-image) chose Rocky Linux 9 from publisher `resf` and left the exact
  URN as a TODO.
- Microsoft: *"CIQ is the endorsed distribution publisher of Rocky Linux on Azure… The RESF publishes the community
  build independently but isn't part of the Azure endorsed distribution program."* Rocky's own docs point only to
  `resf` (Marketplace) or its Community Gallery.
- Publishers with Rocky images in Germany West Central (CLI, 2026-11-22): `resf`, `ciq`, and the legacy RESF
  publisher ID that Rocky's migration guide moves away from.
- `az vm image show` (2026-11-22): all four Rocky 9 x86_64 candidates are Gen2 (`V2`), `DiskControllerTypes: SCSI, NVMe`,
  `TrustedLaunchSupported`, accelerated networking supported, and carry a Marketplace **plan** (terms not yet
  accepted on this subscription).
- Rocky's Rocky 9 build files (kiwi `cloud.xml`) add `WALinuxAgent` and `hyperv-daemons` to the Azure images and
  `cloud-init` to all cloud images. Run Command ([ADR-024](#adr-024-nsg-baseline-and-gw-01-inbound-access)) needs the agent.
- MANA (the v6/v7 network adapter): Microsoft's kernel table lists *"Rocky Linux 9.6 | 5.14 |
  kernel-5.14.0-570.52.1.el9_6"*. Without the driver, *"network connectivity is provided through the hypervisor's
  virtual switch"* (slower, still connected).

### Options considered
| Option | Version (2026-11-22) | Pros | Cons |
|---|---|---|---|
| **A: `resf:rockylinux-x86_64:9-base`** | 9.9.20261112 | Rocky's own build; newest; "Subscription cost: None"; agent and cloud-init in the build files | Not Azure-endorsed; the Run Command docs list Rocky under CIQ |
| B: `resf:rockylinux-x86_64:9-lvm` | 9.9.20261112 | Same build, root on LVM | Extra layer to manage; index data goes on separate data disks anyway |
| C: `ciq:rlc-plus:rocky9` | 9.8.20260806 | Azure-endorsed publisher; free per Microsoft's Rocky options page | Older; CIQ's build, not Rocky's; changes ADR-006 |
| D: `ciq:rocky-community-editions:rocky-community-9` | 9.7.20251123 | CIQ-published community build | A year stale |

### Decision
**A.** All lab VMs use **`resf:rockylinux-x86_64:9-base:latest`**. Record the exact version each VM got
(`storageProfile.imageReference.exactVersion`) in the build log.

### Consequences
- Marketplace terms (plan `9-base`, product `rockylinux-x86_64`, publisher `resf`) are accepted **once per
  subscription**: in the portal as part of the first **Create**, or with `az vm image terms accept` for CLI/Terraform.
  Both change state (Samir's OK first).
- "Official" in ADR-006 means *Rocky's official build*, not Azure-endorsed (clarified there).
- First-boot checks on `gw-01`, then on every new image version:
  - VM agent status **Ready**; `rpm -q WALinuxAgent cloud-init azure-vm-utils`.
  - MANA: `uname -r` at least `5.14.0-570.52.1.el9_6`; `lspci` shows Microsoft device `00ba`; `mana` module present;
    NetworkManager leaves the VF alone (`azure-vm-utils` ≥ 0.6.0 or udev rule `10-azure-unmanaged-sriov.rules`).
    Rocky's build files don't mention MANA, so this is a real check, not a formality.
  - NVMe disks visible (`lsblk`).
- `dnf update` after first boot (the image is a point-in-time build).
- Fits Dsv6/Dsv7 (Gen2 + NVMe), see ADR-026. Rocky 10 SKUs (`10-base`) exist; ADR-006's choice of 9 stands.

### Sources (verified 2026-11-22 via docs-verifier)
- Rocky Linux options on Azure: <https://learn.microsoft.com/en-us/azure/virtual-machines/workloads/rocky-linux/rocky-linux-options>
- Endorsed Linux distributions: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/endorsed-distros>
- Rocky: migration to new Azure images: <https://docs.rockylinux.org/guides/cloud/migration-to-new-azure-images/>
- Rocky 9 kiwi cloud build file: <https://git.resf.org/sig_core/rocky-kiwi-descriptions/raw/branch/r9/cloud/cloud.xml>
- Find Marketplace images / purchase plans: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cli-ps-findimage>
- Generation 2 VMs: <https://learn.microsoft.com/en-us/azure/virtual-machines/generation-2>
- NVMe supported images: <https://learn.microsoft.com/en-us/azure/virtual-machines/enable-nvme-interface>
- Accelerated networking (MANA kernel table): <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-overview>
- MANA overview: <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-mana-overview>
- MANA on Linux: <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-mana-linux>
- Azure Linux VM agent: <https://learn.microsoft.com/en-us/azure/virtual-machines/extensions/agent-linux>
- CLI output: `az vm image list-publishers / list-offers / list-skus / show / terms show`, 2026-11-22.

### Related
- ADRs: ADR-006, ADR-024, ADR-026 · Issues: ISS-003

---

## ADR-026: VM sizes: current generation only

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1 · **Supersedes:** ADR-018

### Context
- `az vm list-skus --all` (2026-11-22, Germany West Central): **all B-series v1 sizes** (B1ls, B1s, B1ms, B2s, B2ms)
  show `Location: NotAvailableForSubscription`, although the BS family quota is 10. Microsoft: B/Bs are
  capacity-restricted since July 2026, and *"Quota is an approved limit; it isn't a capacity reservation or guarantee."*
- Dsv3, [ADR-018](#adr-018-vm-sizing-per-role)'s fallback, is also End of Life (*"retires on November 15, 2029"*)
  and capacity-restricted since July 2026 (deployment *"might fail even though quota is available"*). Not restricted
  for this subscription today.
- Microsoft: *"For general purpose sizes, v6 and v7 series are Current."*
- Usable sizes (policy ∩ quota): D2s_v3, D2s_v6, D2s_v7, all **2 vCPU / 8 GiB, the policy maximum**.
  D2s_v5/D2as_v5 have family quota 0.

| | D2s_v3 | D2s_v6 | D2s_v7 |
|---|---|---|---|
| Lifecycle | End of Life (2029-11-15), capacity-restricted | Current | Current |
| Temp disk | 16 GiB | none | none |
| Generation / disk | Gen1+Gen2, SCSI | Gen2, NVMe | Gen2, NVMe only |
| Accelerated networking | Supported | **Required** (MANA) | Supported |
| Linux $/h (GWC, pay-as-you-go) | 0.115 | 0.121 | 0.152 |

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Current generation (v6/v7) for every role** | No End-of-Life or capacity-restricted series; one platform (Gen2, NVMe, MANA) | Dsv6 + Dsv7 exactly full (20 of 20) in Phase 5 without a quota increase |
| B: ADR-018 fallback: D2s_v3 for `gw-01`, `mgmt-01/02`, `hf-01` | Cheapest; spare family quota | End of Life; deploys can fail despite quota: the B-series trap again |
| C: Mix: `gw-01` on v6, management/HF on D2s_v3 | Headroom | Still depends on a restricted series |

### Decision
**A.** New VMs use only v6/v7 sizes.

| Role | Size | Family |
|---|---|---|
| `gw-01` | **D2s_v6** | Dsv6 |
| `splk-sa-01` (Phase 2) | D2s_v6 | Dsv6 |
| `splk-idx-01..03` | D2s_v6 | Dsv6 |
| `splk-sh-01..03` | D2s_v7 | Dsv7 |
| `splk-mgmt-01`, `splk-mgmt-02`, `splk-hf-01` | D2s_v6 or D2s_v7: assign in Phase 3, after the quota request | Dsv6 / Dsv7 |

Before Phase 3, request a **family quota increase for Dsv6 and Dsv7** (e.g. 10 → 16 each; regional 33 is enough).
Free; needs Samir's and the admin's OK, as for the regional raise ([ADR-004](#adr-004-vcpu-quota-33-regional-10-per-vm-family)).

### Consequences
- Quota per phase (VMs that **exist**, running or deallocated):

| Phase | VMs existing | Dsv6 | Dsv7 | Regional |
|---|---|---|---|---|
| 1 | `gw-01` | 2 | 0 | **2** |
| 2 | + `splk-sa-01` | 4 | 0 | **4** |
| 3 | `gw-01`, `idx-01`, `sh-01`, `mgmt-02`, `hf-01` (standalone deleted) | 4 + mgmt/HF | 2 + mgmt/HF | **10** |
| 4 | + `idx-02`, `idx-03`, `mgmt-01` | 8 + mgmt/HF | 2 + mgmt/HF | **16** |
| 5 | + `sh-02`, `sh-03` | 8 + mgmt/HF | 6 + mgmt/HF | **20** |

  Without the increase Phase 5 still fits exactly: one management/HF role on Dsv6 (10 of 10), two on Dsv7 (10 of 10).
  `splk-sa-01` must be deleted before Phase 4 either way.
- `gw-01` gets 8 GiB for a router (nothing smaller is allowed). It is also the first test of image + NVMe + MANA
  ([ADR-025](#adr-025-rocky-linux-9-image-resf-9-base-gen2)) before any Splunk node.
- No burstable sizes: CPU credits no longer apply (sizing.md's "B2ms credits" resize trigger goes away).
- Resizing later can only move between the allowed 2 vCPU / 8 GiB sizes; the policy cap, not the size choice, is the ceiling.
- Optional Azure cloud endpoints ([ADR-017](#adr-017-endpoints-mostly-local-vmware-and-vps)) only if quota allows;
  endpoints stay mostly local.
- Compute cost only while running: Phase 1 `gw-01` $0.121/h; Phase 5 (10 VMs) about $1.3–1.4/h.

### Sources (verified 2026-11-22 via docs-verifier unless marked)
- Retirements and capacity restrictions: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions>
- Size lifecycle overview: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/lifecycle-overview>
- v6/v7 modernization overview: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/sizes-v6-v7-modernization-overview>
- Dsv3 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv3-series>
- Dsv6 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv6-series>
- Dsv7 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv7-series>
- B-series v1: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bv1-series> (verified 2026-11-21)
- Azure Retail Prices API: <https://prices.azure.com/api/retail/prices> (queried 2026-11-22)
- CLI output: `az vm list-skus --all`, `az vm list-usage`, 2026-11-22.

### Related
- ADRs: ADR-004, ADR-013, ADR-017, ADR-018 (superseded), ADR-025 · Issues: ISS-005, ISS-012

---

## ADR-027: Stopping lab VMs: deallocate script plus auto-shutdown safety net

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1

### Context
- Billing states: *Stopped* (the PowerOff API, or a shutdown inside the guest OS) is **still billed**; *Deallocated*
  is not billed for compute. Disks and public IPs bill either way.
- `az vm deallocate`: charges no longer apply. `az vm stop`: only powers the VM off.
- Per-VM **Auto-shutdown** (portal blade): the docs say *"shutting down the VMs"*. They don't say deallocate.
  Time zone defaults to UTC; email or webhook notification *"30 minutes before"*, with skip / delay 1 h / 2 h links.
- Start/Stop VMs v2: archived docs, *"No further development, enhancements, or updates"*; deploys its own billed resources.
- Deallocated VMs still count toward quota ([ADR-004](#adr-004-vcpu-quota-33-regional-10-per-vm-family)).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: `scripts/lab-stop.sh` (deallocate by tag) + per-VM Auto-shutdown as a safety net** | A forgotten stop can't bill all night; the script handles the normal, orderly case | Auto-shutdown's deallocation must be tested |
| B: Script only | One explicit mechanism | Forget once and everything bills until the next session |
| C: Auto-shutdown only | Zero effort | Deallocation not documented; fixed time; no orderly cluster shutdown later |
| D: Start/Stop VMs v2 | Scheduled, multi-VM | Archived; extra billed resources; overkill for one lab |

### Decision
**A.**
- `scripts/lab-stop.sh` runs `az vm deallocate` for every VM tagged `project=splunk-lab`, always with
  `--subscription "Samir"`, and ends by listing power states (all must be `VM deallocated`). Never `az vm stop`.
- Every lab VM gets **Auto-shutdown** at a fixed late-evening time in Samir's local time zone (set explicitly; the
  default is UTC), with an email notification 30 minutes before.

### Consequences
- **Test on the first trigger** (`gw-01`):
  `az vm get-instance-view -g rg-splunklab-gwc -n gw-01 --subscription "Samir" --query "instanceView.statuses[?starts_with(code,'PowerState/')].code" -o tsv`
  must print `PowerState/deallocated`. If it only stops, log an issue and replace the safety net
  (candidate: Azure "Scheduled actions for VMs", not yet verified).
  **Passed 2026-11-25** (01:02 UTC+4, graceful; [ISS-017](issues.md#iss-017-auto-shutdown-did-not-fire-on-short-lead-tests)).
- `lab-stop.sh`: first real run 2026-11-26, 46 seconds, 0 lab VMs left running.
- Later phases: the script owns the shutdown order (Phase 4: indexer cluster maintenance mode before peers stop;
  Phase 5: the SHC). Auto-shutdown stays a last resort, not the routine.
- Companion scripts `lab-start.sh` and `lab-status.sh` (roadmap Phase 1).
- The notification email address lives in Azure only, never in the repo.

### Sources (verified 2026-11-22 via docs-verifier unless marked)
- Auto-shutdown a VM: <https://learn.microsoft.com/en-us/azure/virtual-machines/auto-shutdown-vm>
- DevTest Labs auto-shutdown (notifications): <https://learn.microsoft.com/en-us/azure/devtest-labs/devtest-lab-auto-shutdown>
- VM states and billing: <https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing>
- `az vm` reference: <https://learn.microsoft.com/en-us/cli/azure/vm>
- Start/Stop VMs v2 (archived): <https://learn.microsoft.com/en-us/previous-versions/azure/functions/start-stop-vms/overview>

### Related
- ADRs: ADR-004, ADR-022, ADR-026

---

## ADR-028: Tailscale subnet router keeps SNAT on (revisit in Phase 3)

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1

### Context
- *"By default, when you advertise subnet routes, Tailscale uses source network address translation (SNAT)."*
  Turning it off (`--snat-subnet-routes=false`, Linux only) requires a return route for 100.64.0.0/10 via the router.
- Azure's built-in route for 100.64.0.0/10 has next hop **None** (dropped). With SNAT off, Azure needs NIC IP forwarding
  (to *"send network traffic with a different source IP address"*), a route table (100.64.0.0/10 → VirtualAppliance
  10.10.5.10) on every Splunk subnet, and NSG changes to [ADR-024](#adr-024-nsg-baseline-and-gw-01-inbound-access).
- With SNAT on, forwarded traffic leaves with `gw-01`'s own IP. Neither Microsoft nor Tailscale states whether NIC IP
  forwarding is still needed; Tailscale's Azure guide doesn't enable it.
- Phase 3: syslog from tailnet sources would arrive from 10.10.5.10.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Keep SNAT on; revisit in Phase 3 (syslog design)** | Tailscale default; matches ADR-024's rules; no route tables or IP forwarding | Until then all tailnet traffic appears to come from `gw-01` |
| B: SNAT off now | Real 100.x sources everywhere | IP forwarding + a UDR on 4 subnets + ADR-024 rule rewrite + firewalld masquerade care, before anything works |

### Decision
**A.** Default SNAT stays on.

### Consequences
- `gw-01` bootstrap (Run Command): kernel IP forwarding (`net.ipv4.ip_forward`, `net.ipv6.conf.all.forwarding`, per
  KB 1019); check firewalld masquerade (KB 1019 notes it for firewalld); advertise
  `10.10.0.0/16,168.63.129.16/32` (the /32 for DNS, ADR-029); `--accept-dns=false` on `gw-01`.
- Azure NIC IP forwarding stays **off** at first. If forwarded traffic fails, enable it (free NIC setting) and log an issue.
- Phase 3: decide whether source IPs matter for syslog (a UF on the source host sets its own `host` field).
  Turning SNAT off then is the change ADR-024 already describes.

### Sources (verified 2026-11-22 via docs-verifier unless marked)
- Tailscale subnet routers (KB 1019): <https://tailscale.com/kb/1019/subnets>
- Tailscale site-to-site (KB 1214): <https://tailscale.com/kb/1214/site-to-site>
- Tailscale on an Azure Linux VM (KB 1142): <https://tailscale.com/kb/1142/cloud-azure-linux>
- NIC IP forwarding: <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-network-interface>
- Virtual network traffic routing: <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview>

### Related
- ADRs: ADR-012, ADR-024, ADR-029 · [`network.md`](architecture/network.md) SNAT note

---

## ADR-029: DNS: Azure Private DNS zone splunklab.internal with autoregistration

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1

### Context
- [ADR-022](#adr-022-naming-tagging-address-plan-and-admin-user) deferred DNS names. Microsoft: *"don't use .local
  domain for your private DNS zone. Not all operating systems support this domain."*
- Azure default DNS: VMs in the same VNet resolve each other's hostnames; *"The Azure-created DNS suffix can't be modified."*
- Private DNS zones: a VNet links to **one** zone with autoregistration; single-label zone names aren't supported;
  autoregistration creates A records for the primary NIC only (no PTR); records are removed when a VM is deallocated.
- Price (Retail Prices API): $0.50 per zone per month (first 25 zones), $0.40 per million queries.
- Tailnet clients: Tailscale's Azure guide advertises `168.63.129.16/32` and adds a split-DNS nameserver (documented
  for `internal.cloudapp.net`). For private zones, Tailscale's reference architecture uses an Azure DNS Private
  Resolver inbound endpoint (about $180/month).
- Splunk 10.6: no page found that requires FQDNs; `serverName` defaults to `$HOSTNAME`.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Private DNS zone `splunklab.internal`, autoregistration** | Azure-native; no record upkeep; names = VM names; real FQDNs | $0.50/month; records vanish while a VM is deallocated; tailnet path for a custom zone is undocumented (test) |
| B: Same zone, manual A records | Records survive deallocation | Manual upkeep for every VM |
| C: `/etc/hosts` everywhere | Free; no Azure dependency | Drift across ~11 files; no DNS practice |
| D: Azure default DNS only | Free; matches Tailscale's guide | Azure-generated suffix; less explicit naming |
| E: Private zone + DNS Private Resolver | Tailscale's documented path for private zones | ~$180/month, far over the €50 budget |

### Decision
**A.** Private DNS zone **`splunklab.internal`**, linked to `vnet-splunklab-gwc` with **autoregistration on**.
Names are `<vm-name>.splunklab.internal` (e.g. `splk-idx-01.splunklab.internal`). Tailnet clients: `gw-01` advertises
`168.63.129.16/32`; Tailscale split DNS sends `splunklab.internal` to `168.63.129.16`.

### Consequences
- A billing resource ($0.50/month + queries): create it with the `gw-01` build, so `gw-01` registers itself; tags
  per ADR-022 (`role=network`).
- Records disappear while a VM is deallocated and return at start; static IPs (ADR-022) keep addresses stable.
- Splunk configs (Phase 2+) prefer FQDNs over IPs.
- Test at the `gw-01` build: on `gw-01` `getent hosts gw-01.splunklab.internal`; from the laptop over the tailnet
  `nslookup gw-01.splunklab.internal`. If the tailnet path fails, fall back to laptop hosts entries (not the Resolver).
- `.internal` is used as a private-use suffix (ICANN reserved it in 2024, URL to verify); two labels as required.
- 168.63.129.16 isn't filtered by NSGs (ADR-024).

### Sources (verified 2026-11-22 via docs-verifier unless marked)
- Private DNS zone: <https://learn.microsoft.com/en-us/azure/dns/private-dns-privatednszone>
- Private DNS overview: <https://learn.microsoft.com/en-us/azure/dns/private-dns-overview>
- Autoregistration: <https://learn.microsoft.com/en-us/azure/dns/private-dns-autoregistration>
- Private DNS FAQ: <https://learn.microsoft.com/en-us/azure/dns/dns-faq-private>
- Name resolution for VMs: <https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-name-resolution-for-vms-and-role-instances>
- Tailscale on an Azure Linux VM: <https://tailscale.com/kb/1142/cloud-azure-linux>
- Tailscale Azure reference architecture: <https://tailscale.com/docs/reference/reference-architectures/azure>
- Splunk 10.6 server.conf (`serverName`): <https://help.splunk.com/en/data-management/splunk-enterprise-admin-manual/10.6/configuration-file-reference/10.6.0-configuration-file-reference/server.conf>

### Related
- ADRs: ADR-022, ADR-024, ADR-028

---

## ADR-030: Claude Code permissions: read-only lookups and official docs without prompts

- **Date:** 2026-11-22 · **Status:** Superseded by ADR-031 (same day: interpreters prompt again, `*.azure.com` narrowed) · **Phase:** 1

### Context
- ISS-009 narrowed the allow list to exact forms. Its premise was that Claude reads and searches through its own
  Read/Glob/Grep tools, which honor the deny rules.
- That no longer holds: this Claude Code version (2.1.326) offers no Grep/Glob tool, and `grep` in Claude's shell is
  a built-in ugrep run with `--ignore-files`, so recursive searches skip gitignored folders such as `secrets/`.
- Claude Code auto-approves a built-in read-only set (`ls`, `cat`, `head`, `tail`, `grep`, `find`, `wc`, `diff`,
  `stat`, `du`, `which`, `cd`). The remaining prompts came from web fetches, tools outside that set (`jq`,
  `python3`, `awk`, `curl`), paths outside the project (Claude's scratchpad) and unusual quoting.
- "Don't ask again" clicks had saved about 25 one-off exact commands in `settings.local.json`, plus `Bash(az vm *)`.
  The project ask rules still caught create/delete/start/deallocate, but `az vm open-port` and `az vm auto-shutdown`
  matched no ask rule.
- Docs (verified 2026-11-22):
  - Evaluation is deny → ask → allow, across all settings files. An allow in `settings.local.json` doesn't
    outrank a project ask rule.
  - `Read()` denies block `cat secrets/x`, but not `grep -r pattern .` or a subprocess that opens files itself.
  - `WebFetch(domain:x.com)` matches that host only; subdomains need `domain:*.x.com`.
  - Every subcommand of a compound command must be allowed.
- Samir (2026-11-22): read-only commands and official docs fetches shouldn't need permission, including
  processing their output.

### Options considered
Shell:
| Option | Pros | Cons |
|---|---|---|
| A: Curated read-only set (`jq`, `rg`, `sort`, `cut`, …) + read-only `az` forms | Most prompts gone; keeps ISS-009's "no broad exec" | `python3`, `awk`, `sed` still prompt |
| **B: A + `python3`, `awk`, `sed`** | Almost no prompts for lookups and output processing | They can read or write any file; deny rules only catch commands that name a protected path |
| C: OS-level sandbox now (`denyRead` for secrets, auto-allow sandboxed Bash) | Hard boundary | Needs `bubblewrap` + `socat` (sudo); `az`/`git`/`gh` need network or exclusion rules; a session of its own |
| D: Status quo | Strictest | Constant prompts; one-off rules pile up |

Web:
| Option | Pros | Cons |
|---|---|---|
| A: Exact official hosts | Smallest surface | A new docs host prompts until added |
| **B: Official domains and all their subdomains** + `WebSearch` | No prompts on official sources | Includes community pages under those domains (forums, blogs) |
| C: Any domain | No prompts | Any page can carry prompt-injection text; fetch URLs could leak data anywhere |

### Decision
**Shell B and Web B** (Samir's choice).
- `.claude/settings.json` allow: text tools (`cat`, `head`, `tail`, `grep`, `rg`, `diff`, `jq`, `sort`, `uniq`,
  `cut`, `tr`, `column`, `nl`, `file`, `stat`, `which`, `type`, `command -v`), `awk`, `sed`, `python3`.
- Read-only `az` forms: `vm image list/list-publishers/list-offers/list-skus/show`, `vm image terms show`,
  `network private-dns … list/show`, `network nat gateway list/show`, `consumption usage list`.
- `WebSearch`, and `WebFetch` for apex + `*.` of the official domains: splunk.com, microsoft.com, azure.com,
  claude.com, anthropic.com, tailscale.com, rockylinux.org, resf.org, redhat.com, fedoraproject.org, hashicorp.com,
  terraform.io, wireguard.com. Exact hosts: splunk.github.io, firewalld.org, git-scm.com, docs.github.com,
  jmespath.org.
- Ask list extended:
  - `python3 -m pip`, `python3 -m venv`
  - state-changing `az` verbs: `accept`, `assign`, `attach`, `detach`, `enable`, `disable`, `open-port`,
    `auto-shutdown`, `run-command`, `capture`, `convert`, `import`, `reset`, `repair`, `install-patches`
- `settings.local.json` cleaned:
  - removed `Bash(az vm *)` and the one-off entries now covered
  - added Claude's scratchpad (`/tmp/claude-1000/<project>/`) as a working directory

### Consequences
- Rule 9 of `mentoring.md` is unchanged: Azure changes, commits, pushes, deletes, SSH and installs still need
  Samir's OK. `mentoring.md` rule 1 now says read-only lookups run without asking.
- Residual risk:
  - A `python3`/`awk`/`sed` command that reaches a protected file without naming it (e.g. a computed path) is not
    blocked.
  - Protection rests on gitignore, the deny rules, the pre-commit leak check and Claude following the rules.
  - The OS-level sandbox (roadmap Phase 6, optional) is the only hard boundary. Consider moving it earlier
    before real secrets (license, passwords) are in `secrets/`.
- New broad allow rules need an ADR, not a "don't ask again" click (`security-and-secrets.md`).
- ISS-009's lesson "prefer narrow, exact allow rules" still applies to **state-changing** commands.

### Sources (verified 2026-11-22 via claude-code-guide)
- Permissions (read-only commands, compound commands, Read/Edit, WebFetch, precedence): <https://code.claude.com/docs/en/permissions>
- Settings precedence and workspace trust: <https://code.claude.com/docs/en/settings>
- Sandboxing (Linux/WSL2 needs `bubblewrap` + `socat`; `autoAllowBashIfSandboxed`): <https://code.claude.com/docs/en/sandboxing>
- Security (untrusted content): <https://code.claude.com/docs/en/security>

### Related
- ADRs: ADR-019, ADR-020 · Issues: ISS-008, ISS-009

---

## ADR-031: Claude Code permissions: interpreters prompt; exact hosts where customers own subdomains

- **Date:** 2026-11-22 · **Status:** Accepted · **Phase:** 1 · **Supersedes:** ADR-030

### Context
- ADR-030 auto-allowed read-only tools, `python3`/`awk`/`sed`, `WebSearch`, and `WebFetch` for official domains plus
  all their subdomains.
- An automated security review of that commit found:
  - **Interpreters + auto-allowed web content.** `python3` can open network connections, `awk` has `system()`, and
    GNU `sed` has an `e` command. A prompt-injected page could lead to a one-liner that reads a file and sends it to
    any host, without a prompt. That gets around both the domain allowlist and the deny rules.
  - **`*.azure.com` includes customer-controlled hosts**, e.g. `<name>.<region>.cloudapp.azure.com`, the public DNS
    name of anyone's VM. That makes it an exfiltration channel via fetch URLs.
  - **Exec/write flags of "read-only" tools:** `rg --pre <program>` runs a program per file;
    `sort --compress-program` runs a program; `sort -o` writes a file.
  - `cat`/`grep`/`head`/`tail`/`jq` can read files the deny rules don't name.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Interpreters prompt again; keep the rest; fix `*.azure.com` and the exec flags** | Closes the injection → code → exfiltration path; `jq` covers most output processing | A prompt for Python/awk one-liners |
| B: Keep ADR-030, add the sandbox soon | No prompts | Until then only Claude's rule-following stops fetched text from running code |
| C: Keep ADR-030 as is | No prompts | Findings stay open |

### Decision
**A** (Samir's choice for the interpreters; the domain and flag fixes follow from the same review).
- Removed `Bash(python3 *)`, `Bash(awk *)`, `Bash(sed *)` from allow. They prompt again, and `python3 -m pip` / `venv`
  stay on the ask list.
- `WebFetch(domain:*.azure.com)` → `WebFetch(domain:prices.azure.com)`. Azure docs live under `*.microsoft.com`.
- Remove `Bash(sort *)` and `Bash(rg *)` from allow.
  - Corrected 2026-11-22: a second review showed that deny patterns can't hold. `--co=<prog>` abbreviates
    `--compress-program`, and `-uo file` bundles `-o`.
  - ripgrep 14.1 also has `--hostname-bin=COMMAND`, besides `--pre`.
  - Both tools are left to Claude Code's built-in checks or a prompt, per ISS-009: don't patch a broad allow with
    denies. Search uses the shell's `grep` (built-in, gitignore-aware).
- Everything else from ADR-030 stands:
  - the read-only text tools and read-only `az` forms
  - `WebSearch`, and the official domains with subdomains
  - the extended ask list and the local cleanup

### Consequences
- Acknowledged, not changed: `cat`/`grep`/`head`/`tail`/`jq` can read files outside the protected paths. Samir asked
  for them explicitly, and Claude Code auto-approves `cat`/`grep`/`head`/`tail` by itself anyway. Secrets stay covered by:
  - the `Read()` and Bash-twin denies on secret paths
  - the gitignore-aware shell `grep`
  - the pre-commit leak check
- Rule for later changes: no wildcard on domains where customers own subdomains (e.g. `*.azure.com`, `*.github.io`).
  Interpreters stay out of allow while web fetches are auto-allowed, unless the sandbox is on.
- The OS-level sandbox (roadmap, optional) remains the only hard boundary. Enabling it would make it reasonable to
  revisit interpreters.

### Sources
- Same as ADR-030 (Claude Code permissions, settings, sandboxing, security docs; verified 2026-11-22).
- `rg --pre`: `rg --help` (ripgrep), (URL to verify) <https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md>
- GNU sed `e` command and GNU awk `system()`: GNU manuals (URL to verify) <https://www.gnu.org/software/sed/manual/sed.html>

### Related
- ADRs: ADR-030 (superseded), ADR-019, ADR-020 · Issues: ISS-008, ISS-009

---

## ADR-032: Tailnet policy: tagged subnet router, least-privilege grants, auto-approved routes

- **Date:** 2026-11-23 · **Status:** Accepted · **Phase:** 1

### Context
- `gw-01` joins the tailnet as a subnet router for `10.10.0.0/16,168.63.129.16/32` (ADR-028, ADR-029) and has a
  public IP (ADR-023): the most exposed device in the tailnet.
- Tags must exist in `tagOwners` before a device uses them. A tagged device loses user identity, and its node key
  expiry is off by default (good for a VM deallocated for days).
- Auth keys: one-off or reusable, ephemeral, pre-approved, tags, expiry 1–90 days. Devices stay authorized after the
  key expires. Ephemeral nodes are removed 30–60 min after last activity.
- Routes: manual approval (Machines › device › **Subnets**) or `autoApprovers` (all plans). Auto-approval applies only
  at the first advertisement, one entry per route (the /32 isn't inside the /16).
- The default policy is allow-all (legacy `acls`). `grants` is the preferred syntax: deny by default, one-way.
  A grant permits traffic; it doesn't approve routes.
- Docs gap: with no `acls` section Tailscale applies allow-all; no page says whether that holds when `grants` exists.
  Policy `tests` run on every save, and a failing test rejects the save.
- Tests allow no wildcards or CIDRs, so naming our own devices needs the login email (not public-safe).

### Options considered
| Question | Option | Pros | Cons |
|---|---|---|---|
| Route approval | **1A: `autoApprovers`** | Same on every rebuild; policy as code; /32 can't be forgotten | One less visible step; first advertisement only |
| | 1B: manual in console | Every route clicked and seen | Repeat per rebuild; a forgotten /32 silently breaks split DNS |
| Access | **2A: grants, least privilege** | `gw-01` can't open connections into the tailnet; current syntax; later phases add grants | More to write and test; a mistake blocks access until fixed |
| | 2B: default allow-all | Nothing to debug | Internet-facing `gw-01` reaches every device; legacy syntax |
| Source of truth | **3A: repo copy, pasted by hand** | Versioned, reviewable; GitOps/Terraform-ready (Phase 6) | Can drift; must re-paste after each change |
| | 3B: console only | One place | History only in Tailscale's audit log |

### Decision
**1A, 2A, 3A.** [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson):
- Tag `tag:subnet-router`, owned by `autogroup:admin`; `autoApprovers` for both routes.
- Grants from `autogroup:member` only: `autogroup:self` (all), `10.10.0.0/16` (all), `168.63.129.16/32` (`udp:53`,
  `tcp:53`), `tag:subnet-router` (`tcp:22`, `icmp:*`).
- No grant has the tag as source. No `acls` and no `ssh` section (Tailscale SSH is off; the lab uses OpenSSH).
- `tests`: the tag can't reach the admin's devices; the admin reaches `gw-01`:22 but not :8000.
- `gw-01` auth key: one-off, **not ephemeral**, pre-approved, tag `tag:subnet-router`, 1-day expiry. Generated at
  build time and typed only into Run Command.

### Consequences
- The first save closes the docs gap: if the "tag can't reach admin" test passes, grants-only is deny by default.
- `gw-01` must be tagged at its first advertisement (tagged key and `--advertise-routes` in the same `tailscale up`).
  Otherwise remove the routes and advertise them again.
- `10.10.0.0/16` with `*` includes `10.10.5.10`, so the `tcp:22` limit on the tag's tailnet address is mostly
  cosmetic. TODO (phase 6): per-tier grants.
- Repo and console differ only in `<admin-email>`. Edit the repo first, then paste; never change only the console.
- Phase 3: log sources (GOAD, VPS) join **tagged**, with grants to ingest ports only.
- Keep `168.63.129.16:53` in any tightened policy (split DNS).

### Sources (verified 2026-11-23 via docs-verifier)
- Tags: <https://tailscale.com/kb/1068/tags> · Key expiry: <https://tailscale.com/kb/1028/key-expiry>
- Auth keys: <https://tailscale.com/kb/1085/auth-keys> · Ephemeral nodes: <https://tailscale.com/kb/1111/ephemeral-nodes>
- Subnet routers: <https://tailscale.com/kb/1019/subnets>
- Policy syntax (`tagOwners`, `autoApprovers`, `tests`): <https://tailscale.com/kb/1337/policy-syntax>
- Grants: <https://tailscale.com/kb/1324/grants> · Grants syntax: <https://tailscale.com/kb/1538/grants-syntax>
- ACLs (default policy): <https://tailscale.com/kb/1018/acls> · Tailscale SSH: <https://tailscale.com/kb/1193/tailscale-ssh>

### Related
- ADRs: ADR-012, ADR-023, ADR-024, ADR-028, ADR-029

---

## ADR-033: Screenshots: raw ones stay local, cleaned copies in docs/images, leak check blocks images elsewhere

- **Date:** 2026-11-24 · **Status:** Accepted · **Phase:** 1

### Context
- Portal builds use screenshot checkpoints: 45 in the 2026-11-23 session alone. Samir wants to keep them for
  future guides.
- Raw screenshots can show the subscription ID, tenant name, public IPs and the login email: everything
  `security-and-secrets.md` keeps out of git. The repo will be public (ADR-019), and a pushed file stays in history.
- `check-public-safe.sh` searches text and skipped binary files silently: a screenshot passed with no warning.
  `git diff` shows an image only as "Binary files differ", which is easy to skim past.
- `.gitignore` can't re-include a file whose parent directory is excluded (so `dir/*`, not `dir/`);
  `git add -f` adds ignored files anyway.
- Claude Code keeps transcripts (images included) in `~/.claude/projects/` for 30 days by default
  (`cleanupPeriodDays`): the chat is not an archive.
- The portal drifts (DNS moved under *Network foundation*; preview Create-VM), so guide images usually need
  retaking. The build log's text tables age better.

### Options considered
| Question | Option | Pros | Cons |
|---|---|---|---|
| Raw screenshots | **1A: gitignored `screenshots/` in the repo** (README tracked) | Next to the build log; Claude can read them for guides | `git add -f` can still stage one (→ 2A) |
| | 1B: outside the repo | git can never reach them | Separate from the docs; paths handed over per guide |
| | 1C: don't keep them | No risk; guide images match the current UI | One-off screens lost (empty tailnet, ISS-015 error, ISS-016 serial log) |
| Leak check | **2A: block images outside `docs/images/`, list the ones inside** | Closes the "can't read pixels" gap in a few lines | One more rule; a real image elsewhere must move first |
| | 2B: gitignore and diff review | Nothing to change | "Binary files differ" is easy to skim past |

### Decision
**1A, 2A.**
- `.gitignore`: `screenshots/*` + `!screenshots/README.md`. One folder per session, named after its journal entry;
  files named `NN-<topic>-<what>.png` in time order, public-safe words only. The 86 screenshots from 2026-11-20 to
  2026-11-24 are sorted and renamed this way.
- New screenshots come from the session transcript: at `/session-end`, `scripts/extract-session-screenshots.sh`
  saves the images pasted since the last commit into the session's folder (unchanged, never overwrites), and Claude
  renames them. Kept minimal on purpose (Samir: no overengineering).
- `check-public-safe.sh`: png, jpg/jpeg, gif, webp, bmp, tif/tiff, heic, avif (any case) outside `docs/images/` are
  a finding. Inside, they pass and are listed "check by eye". This runs before the binary skip. SVG is text: normal checks.
- For a guide: pick, crop/blur, copy to `docs/images/<guide>/`, check by eye.

### Consequences
- Tested 2026-11-24 with fake PNGs: `screenshots/raw.PNG` → finding, exit 1; `docs/images/ok.png` (relative and
  absolute path) → listed, exit 0. `--all` still clean (62 files).
- The leak check can't verify a blur: `docs/images/` relies on the by-eye review.
- Other binary files (PDF, office documents) are still skipped silently. Revisit if we ever need to commit one.
- `--no-verify` still needs Samir's explicit OK.
- The first 83 came from the Windows Snipping Tool's auto-save folder. Extraction test, 2026-11-24:
  - All 44 pasted images of session 05 and all of sessions 02–03 are byte-identical to the originals (same SHA-256).
  - Session 05's transcript held 3 clipboard-only shots that Windows never saved; they're now 20, 21 and 23 in its folder.
  - Images wider than 1920 px are untested: the only ones are from session 01, whose transcript isn't in this project.

### Sources (verified 2026-11-24: git pages via docs-verifier, data-usage via web fetch)
- gitignore (re-include rule, `dir/*`): <https://git-scm.com/docs/gitignore> · `git add -f`: <https://git-scm.com/docs/git-add>
- Hooks (pre-commit, `core.hooksPath`): <https://git-scm.com/docs/githooks> · `--no-verify`: <https://git-scm.com/docs/git-commit>
- Binary detection, "Binary files differ": <https://git-scm.com/docs/gitattributes>
- Claude Code transcripts, 30 days, `cleanupPeriodDays`: <https://code.claude.com/docs/en/data-usage>

### Related
- ADRs: ADR-019

## ADR-034: Rocky Linux 9 on accelerated networking: mask 60-net.rules before the second boot

- **Date:** 2026-11-24 · **Status:** Accepted · **Phase:** 1

### Context
- All lab VMs run `resf:rockylinux-x86_64:9-base` ([ADR-025](#adr-025-rocky-linux-9-image-resf-9-base-gen2)) on
  Dsv6/Dsv7 sizes ([ADR-026](#adr-026-vm-sizes-current-generation-only)), which require accelerated networking with
  MANA.
- The VF shares the synthetic NIC's MAC. Microsoft: *"IP addresses are assigned only to the synthetic interface"*.
- [ISS-016](issues.md#iss-016-gw-01-vm-agent-unresponsive-after-the-private-ip-change-mana-vf-eth1-got-an-ip): from
  the **second boot** on, RHEL's `60-net.rules` runs `rename_device`.
  - The rule comes from `initscripts-rename-device`, which `initscripts` requires.
  - `rename_device` matches cloud-init's `ifcfg-eth0` `HWADDR` **by MAC only** and tries to rename the VF to `eth0`.
  - The rename fails, udev discards the VF's `NM_UNMANAGED=1`, and NetworkManager runs DHCP on the VF. The agent goes
    unresponsive.
  - Boot 1 is fine because cloud-init writes `ifcfg-eth0` after udev has named the NICs.
- The same bug was reported on RHEL 9.0 (Bugzilla 1990786, Mellanox VFs); no shipped fix was found.
- On Azure, cloud-init rewrites the network config on every boot (Bugzilla 2144898), so editing `ifcfg-eth0`
  doesn't last.
- Masking `60-net.rules` fixed `gw-01`, verified 2026-11-24 after a reboot and after a deallocate/start.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Baseline for every Rocky 9 VM**: mask before the 2nd boot + post-start check | Prevents the outage on every Splunk node; one documented rule; reusable in Phase 6 (cloud-init/Terraform) | Must be applied at creation or first boot; re-check per image version |
| B: `gw-01` only; decide per VM in Phase 2 | No commitment yet | Easy to forget; the first Splunk VM breaks on its 2nd boot |

Alternatives to the mask itself were rejected in ISS-016:
- removing `initscripts-rename-device` (`initscripts` requires it, so dnf would remove more)
- a NetworkManager-only guard (the udev event still fails)
- editing `ifcfg-eth0` (cloud-init rewrites it)

### Decision
**A** (Samir, 2026-11-24).
- Every Rocky Linux 9 VM in the lab gets `/etc/udev/rules.d/60-net.rules -> /dev/null` before its second boot.
- After every start, and in each VM's first-boot checks: the VF (`eth1`) has no IP, and `udevadm info` shows
  `NM_UNMANAGED=1`.
- How it's applied at creation: cloud-init `bootcmd` in custom data, decided in
  [ADR-038](#adr-038-applying-the-adr-034-mask-at-vm-creation-cloud-init-bootcmd-in-custom-data) (2026-11-26).

### Consequences
- It turns off `HWADDR`-based renaming for all NICs. That isn't needed: `net.ifnames=0` and cloud-init's driver-aware
  `70-persistent-net.rules` already name `eth0`.
- Applied at runtime (cloud-init or Run Command), the link should inherit the `udev_rules_t` label from its
  directory (check with `ls -Z`). Only the `rd.break` path needs `touch /.autorelabel`.
- After each VM's first kernel update, run `lsinitrd | grep -E '60-net|rename_device'`. Whether dracut honours the
  `/etc` mask is not documented.
- Re-check with each new image version. If a fix ships, supersede this ADR.
- The post-start check joins the ADR-025 first-boot checks and the `scripts/` lab start tooling.

### Sources (verified 2026-11-24 via docs-verifier)
- How accelerated networking works: <https://learn.microsoft.com/azure/virtual-network/accelerated-networking-how-it-works>
- azure-vm-utils (udev rule `10-azure-unmanaged-sriov.rules`): <https://learn.microsoft.com/azure/virtual-machines/linux/azure-virtual-machine-utilities>
- udev(7), systemd 252 (`/etc` overrides `/usr/lib`; `/dev/null` symlink disables a rules file): <https://www.freedesktop.org/software/systemd/man/252/udev.html>
- Red Hat Bugzilla 1990786 (failed rename discards `NM_UNMANAGED`; workaround: remove `60-net.rules`): <https://bugzilla.redhat.com/show_bug.cgi?id=1990786>
- Red Hat Bugzilla 2144898 (cloud-init rewrites the network config on every boot on Azure): <https://bugzilla.redhat.com/show_bug.cgi?id=2144898>

### Related
- ADRs: ADR-025, ADR-026, ADR-027
- Issues: ISS-016

---

## ADR-035: lab-start checks guests over SSH plus VM agent status

- **Date:** 2026-11-24 · **Status:** Accepted · **Phase:** 1

### Context
- [ADR-034](#adr-034-rocky-linux-9-on-accelerated-networking-mask-60-netrules-before-the-second-boot) requires a check after
  every start: `eth1` has no IP and `NM_UNMANAGED=1`. `scripts/lab-start.sh` has to run it inside the guest.
- ISS-016 broke the VM agent, and Run Command needs the agent.
- The laptop reaches the VNet only through `gw-01` (Tailscale subnet router).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: SSH + agent status** | Tests the path we use; SSH fails fast; agent status is a read-only `az` call | Needs `gw-01` back on the tailnet and an `~/.ssh/config` entry per VM; the key must work without a prompt |
| B: Azure Run Command | Needs no SSH or tailnet | Depends on the agent, which ISS-016 broke, so it can hang; runs as root; a state-changing call |
| C: Agent status only | Simplest | Doesn't check `eth1` or `NM_UNMANAGED`; doesn't meet ADR-034 |

### Decision
**A** (Samir, 2026-11-24). For each VM: agent `Ready`, then SSH answers, then the ADR-034 check over SSH.

### Consequences
- The gateway starts first and must pass before the others start. `lab-stop.sh` deallocates it last.
- TODO (phase 2): add an `~/.ssh/config` `Host` entry for each Splunk VM.
- Checks on `gw-01` passed on 2026-11-24 (already running). First real start 2026-11-25 (after Auto-shutdown had
  deallocated it): all three checks passed in 88 seconds.

### Sources
- None: our own design, no docs page opened for it. Background: ISS-016.

### Related
- ADRs: ADR-022, ADR-027, ADR-034
- Issues: ISS-016

---

## ADR-036: Standalone Splunk: throwaway splk-sa-01 in snet-search

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- Phase 2 needs one standalone Splunk Enterprise 10.6 instance (indexing + search on one box). The roadmap left open:
  a throwaway VM, or a VM that is reused as a Phase 3 node.
- Phase 2 is where we experiment: `etc/system/local` vs apps, test indexes, the Developer license, props/transforms,
  inputs. All of that stays on the instance.
- Hostname = Azure VM name ([ADR-022](#adr-022-naming-tagging-address-plan-and-admin-user)). An Azure VM can't be
  renamed after creation (URL to verify).
- Quota ([ADR-026](#adr-026-vm-sizes-current-generation-only)): Phase 2 = 4 of 33 vCPUs. Phase 5 fits the Dsv6/Dsv7
  families exactly only if the standalone is deleted before Phase 4.
- Address plan (`architecture/network.md`): `snet-search` 10.10.3.0/24 holds the search heads at .11–.13.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Throwaway `splk-sa-01`** | Phase 3 starts clean; the name matches the role; rebuilding is practice for the runbook and Terraform; quota fine (4 of 33) | Its disks bill while it exists; Phase 3 builds new VMs anyway |
| B: Reuse: build as e.g. `splk-idx-01`, run standalone in Phase 2, convert in Phase 3 | One VM fewer to build | Phase 2 experiments carry into the distributed lab; converting a standalone to a peer is messy; the name says indexer while it is a standalone |

### Decision
**A** (Samir, 2026-11-26).
- `splk-sa-01`: D2s_v6 (ADR-026), `resf:rockylinux-x86_64:9-base` (ADR-025), subnet `snet-search`, static private IP
  **10.10.3.21** (set on the NIC at creation if the wizard allows it, otherwise right after, as on `gw-01`).
- Tag `role=standalone` (other tags per ADR-022). No public IP (ADR-012).
- Created with the ADR-038 custom data and the ADR-039 disk layout.

### Consequences
- Delete it (VM, NIC, disks) before Phase 4 at the latest (ADR-026). Deleting it before Phase 3 is fine too.
- `nsg-search` gets the standalone's inbound rules as we need them, from 10.10.5.10 (Tailscale SNAT, ADR-028):
  Splunk Web 8000 first, later 9997 (forwarders) and 8088 (HEC) if tested here. The Phase 3 search head rules can
  reuse the 8000 rule. TODO (phase 2): add each rule to `network.md` and the build log when it is created.
- `scripts/lab-start.sh` / `lab-stop.sh` pick it up by tag; it needs an `~/.ssh/config` entry (ADR-035).

### Sources
- None new: our own design on top of ADR-022, ADR-026 and `network.md`.

### Related
- ADRs: ADR-012, ADR-022, ADR-025, ADR-026, ADR-028, ADR-035, ADR-038, ADR-039

---

## ADR-037: NAT gateway SKU: StandardV2

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- [ADR-023](#adr-023-outbound-internet-nat-gateway-for-splunk-subnets-public-ip-on-gw-01) chose one NAT gateway
  (`ng-splunklab-gwc` + `pip-ng-splunklab-gwc`) for `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`, and left
  the SKU open. Microsoft docs, checked 2026-11-26:
  - StandardV2 is supported in Germany West Central. Excluded regions: *"Canada East, India South Central, Sweden
    South, West India"*.
  - *"We recommend the StandardV2 SKU."* Standard is zonal or no-zone, and *"We don't recommend a nonzonal
    configuration"*. StandardV2 *"is zone-redundant only"*.
  - *"Standard public IPs aren't supported with StandardV2."* StandardV2 public IPs are zone-redundant and static.
  - *"You can't upgrade the Standard SKU to the StandardV2 SKU."*
  - StandardV2 adds ICMP echo, IPv6, NAT64, 100 Gbps and native NAT flow logs. Both SKUs: 50,000 connections per IP
    per destination, 1 VNet, up to 800 subnets.
  - Known issue: attaching StandardV2 to an **empty subnet created before April 2025** can fail. Our subnets were
    created 2026-11-21 (build log entry 3).
  - No official page I could open says "generally available" in so many words. Only DDoS is labeled preview in the
    SKU table.
- Price:
  - Docs: no cost difference between the SKUs.
  - Retail Prices API (2026-11-26): Standard $0.045/h + $0.045/GB (region "Global"); Standard static public IPv4 in
    germanywestcentral $0.005/h.
  - The API has **no StandardV2 hourly meter and no StandardV2 public IP meter** yet. It does list a
    "StandardV2 Log Enabled" meter at $4/month.
- Cost is not a constraint; prefer the vendor-recommended option (Samir, 2026-11-21).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: StandardV2** | Microsoft's recommendation; zone-redundant; ICMP, IPv6, flow logs; no migration later | Needs a StandardV2 public IP whose price isn't published yet; newer, fewer examples; GA not stated outright |
| B: Standard | Mature, many examples; IP price known | Nonzonal by default (not recommended); no upgrade path to StandardV2, only a rebuild |

### Decision
**A** (Samir, 2026-11-26). `ng-splunklab-gwc`, SKU **StandardV2**, with a new StandardV2 public IP
`pip-ng-splunklab-gwc`. Both tagged `role=network`. Associated with the four Splunk subnets, **not** `snet-access`
(ADR-023).
- Before Create, read the portal's cost estimate for the StandardV2 IP. If it is clearly above $0.005/h, or policy
  denies StandardV2, stop and fall back to Standard (no zone). Record the outcome in a new ADR.

### Consequences
- Expected fixed cost from creation: about $32.85 (gateway) + $3.65 (IP, if priced like Standard) ≈ **$36.50/month**,
  plus $0.045/GB processed. It bills while it exists, even with every VM deallocated.
- NAT flow logs stay **off** (the "Log Enabled" meter is $4/month; we don't need them).
- Created just before the first Splunk VM (`splk-sa-01`), so the VM has outbound internet at its first boot (dnf).
- No in-place SKU change later. Switching means a new gateway + IP and re-associating the subnets (short outage).
- TODO (phase 6): check Terraform `azurerm` support for StandardV2 NAT gateways and public IPs.

### Sources (verified 2026-11-26 via docs-verifier)
- NAT gateway SKUs: <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-sku>
- NAT gateway overview: <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview>
- NAT gateway FAQ: <https://learn.microsoft.com/en-us/azure/nat-gateway/faq>
- Reliability in NAT Gateway: <https://learn.microsoft.com/en-us/azure/reliability/reliability-nat-gateway>
- Migrate to StandardV2 (portal steps): <https://learn.microsoft.com/en-us/azure/nat-gateway/nat-gateway-v2-migrate>
- Troubleshoot NAT gateway (known issues): <https://learn.microsoft.com/en-us/troubleshoot/azure/nat-gateway/troubleshoot-nat>
- Public IP addresses (StandardV2 IPs): <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses>
- Azure Retail Prices API: <https://prices.azure.com/api/retail/prices> (queried 2026-11-26, filters `contains(productName, 'NAT Gateway')`, `skuName eq 'StandardV2'`, public IPs in germanywestcentral)

### Related
- ADRs: ADR-022, ADR-023 (its SKU TODO is closed by this ADR)

---

## ADR-038: Applying the ADR-034 mask at VM creation: cloud-init bootcmd in custom data

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- [ADR-034](#adr-034-rocky-linux-9-on-accelerated-networking-mask-60-netrules-before-the-second-boot): every Rocky 9
  VM needs `/etc/udev/rules.d/60-net.rules -> /dev/null` **before its second boot**. Boot 1 is healthy; from boot 2 on
  the VM agent goes unresponsive without it (ISS-016). On `gw-01` it was applied by hand (Serial console, `rd.break`).
- The RESF image runs cloud-init (it writes `ifcfg-eth0` at boot, ISS-016).
- Microsoft and cloud-init docs, checked 2026-11-26:
  - Custom data is passed in `ovf-env.xml` and processed by cloud-init during provisioning (first boot). Max 64 KB.
    *"For single VMs, you can't update custom data in the VM model."* *"We advise not to store sensitive data in
    custom data."*
  - `bootcmd`: frequency *always*, runs *"very early in the boot process"*. `runcmd`: once per instance, run by
    `scripts_user` in the Final stage, after cloud-init has already reported provisioning success to Azure.
  - `write_files` has no symlink option.
  - Run Command uses the VM agent, needs outbound 443, runs as root, up to 90 minutes, one script at a time.
- The portal's Create VM › Advanced tab has a "Custom data (cloud-init)" field (seen at the `gw-01` build, build log
  entry 6). No official page describing that field was found.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: Custom data, `bootcmd`** | Runs very early on every boot, boot 1 included; no VM agent or network needed; re-applies if the link disappears; goes straight into Terraform `custom_data`; no secret in it | Can't be edited after Create; still needs a check before the first reboot |
| B: Custom data, `runcmd` | The usual bootstrap module; runs once | Runs late in boot 1: "VM created" doesn't mean it ran; an early reboot skips it; doesn't re-apply |
| C: Run Command at first boot | What we did on `gw-01`; output in the portal | A manual step to forget; needs the agent (which the bug breaks) and outbound 443; a state-changing call each time |

### Decision
**A** (Samir, 2026-11-26). Every new Rocky 9 VM gets this custom data at Create (portal: Advanced › Custom data).
The file is tracked as `infra/azure/cloud-init/rocky9-baseline.yaml`:

```yaml
#cloud-config
# ADR-034 / ADR-038: mask RHEL's 60-net.rules (rename_device) before the second boot
bootcmd:
  - [ln, -sf, /dev/null, /etc/udev/rules.d/60-net.rules]
```

### Consequences
- First-boot check, **before any reboot** (VM: SSH as `labadmin`):
  - `ls -lZ /etc/udev/rules.d/60-net.rules` → link to `/dev/null`; note the SELinux label (ADR-034)
  - `cloud-init status --long` → `status: done`, exit code 0
  - `sudo grep -i bootcmd /var/log/cloud-init.log` → the module ran
- After the first reboot: the ADR-034 check (`eth1` has no IP, `NM_UNMANAGED=1`), as `lab-start.sh` runs it.
- Microsoft's docs disagree on whether a failing cloud-init script fails provisioning. Expect "succeeded" even if it
  failed, so the check above is the real test.
- The file holds only the mask. Splunk OS prep (user, THP, ulimits, firewalld) is done by hand in Phase 2 to learn it,
  and may move into cloud-init in Phase 6. No secrets ever go into it (it is tracked, and custom data is not
  encrypted).
- Changing the file affects only VMs created afterwards. Existing VMs are changed over SSH.
- `gw-01` keeps its manual mask. Nothing changes there.
- Closes the ADR-034 TODO (phase 2).

### Sources (verified 2026-11-26 via docs-verifier)
- Custom data and cloud-init on Azure VMs: <https://learn.microsoft.com/en-us/azure/virtual-machines/custom-data>
- cloud-init support for Linux VMs: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/using-cloud-init>
- cloud-init deep dive (stages, provisioning report): <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cloud-init-deep-dive>
- Troubleshoot cloud-init: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cloud-init-troubleshooting>
- Run Command (action) for Linux: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/run-command>
- cloud-init modules (`bootcmd`, `runcmd`, `write_files`): <https://docs.cloud-init.io/en/latest/reference/modules.html> (latest docs, 26.2; check `cloud-init --version` on the VM)
- cloud-init boot stages: <https://docs.cloud-init.io/en/latest/explanation/boot.html>
- cloud-init CLI (`status --long`): <https://docs.cloud-init.io/en/latest/reference/cli.html>
- az vm create (`--custom-data`): <https://learn.microsoft.com/en-us/cli/azure/vm?view=azure-cli-latest>

### Related
- ADRs: ADR-025, ADR-034, ADR-035 · Issues: ISS-016

---

## ADR-039: Splunk VM disk layout: one data disk mounted at /opt/splunk

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- The RESF image's OS disk is **10 GiB** (`gw-01`). Policy: Standard SSD only.
- Splunk 10.6 docs, checked 2026-11-26:
  - *"Always configure your index storage to use a separate volume from the operating system."* The install volume
    should sustain at least 800 IOPS (reference hardware).
  - `minFreeSpace` (server.conf `[diskUsage]`) defaults to **5000 MiB**. It watches *"all partitions that contain
    splunk indexes"* and the file system holding `$SPLUNK_HOME/var/run/splunk/dispatch`. Below it, *"Indexing is
    paused"* and *"Incoming data can be lost while indexing is suspended."*
  - The docs give no install-size figure. The RPM installs to `/opt/splunk` by default.
- Microsoft docs, checked 2026-11-26:
  - Automatic root growth at first boot is documented only for Ubuntu. On RHEL-family images it is manual, and it
    differs with and without LVM. The RESF image's layout isn't verified.
  - Data disks: `UUID` in `/etc/fstab` and `nofail`. On v6 sizes the first data disk is `/dev/nvme0n2`.
- Standard SSD prices (Retail Prices API, 2026-11-22): E4 32 GiB $2.40/month, E6 64 GiB $4.80/month.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: OS disk default; one data disk mounted at `/opt/splunk`** | Indexes off the OS volume; no root growth needed; one filesystem for `minFreeSpace`; same pattern for every node; the disk can grow later | Binaries and indexes share one disk (fine at < 1 GB/day) |
| B: Bigger OS disk (32 GiB) with `/opt/splunk`, data disk for `$SPLUNK_DB` only | The classic production split | Depends on root growth on the RESF image (unverified); two filesystems to watch; a bit more cost |
| C: Two data disks (`/opt/splunk` and `$SPLUNK_DB`) | Fullest separation; teaches moving `SPLUNK_DB` | More disks, fstab entries and cost for a throwaway VM; little IOPS gain on small Standard SSDs |

### Decision
**A** (Samir, 2026-11-26), for `splk-sa-01` and as the default for later Splunk nodes.
- OS disk: image default (10 GiB), Standard SSD, delete with VM.
- Data disk `disk-splk-sa-01-data`: **64 GiB Standard SSD (E6)**, LUN 0, delete with VM. Tag `role=standalone`.
- In the guest:
  - one GPT partition, XFS, mounted at `/opt/splunk` **before** Splunk is installed
  - `/etc/fstab` by `UUID` with `nofail`
  - owner `splunk:splunk`
  - SELinux labels restored after the first mount (`restorecon`)

### Consequences
- `$SPLUNK_HOME` and `$SPLUNK_DB` (default `$SPLUNK_HOME/var/lib/splunk`) are on one filesystem, so `minFreeSpace`
  watches one volume. The OS disk keeps only the OS and `/var/log`.
- If the data disk is missing at boot (`nofail`), `/opt/splunk` is an empty directory and `Splunkd.service` fails to
  start. That beats writing indexes onto the OS disk. Decided 2026-11-26 in ADR-040: a `Splunkd.service` drop-in
  with `RequiresMountsFor=/opt/splunk`, so systemd doesn't start splunkd at all without the mount.
- Cost: $4.80/month while the disk exists (throwaway: deleted with `splk-sa-01`).
- Small Standard SSDs stay below Splunk's 800 IOPS figure. Acceptable for a lab. Looked up 2026-11-26 (session 11, via
  docs-verifier):
  - E6: up to 500 IOPS / 100 MB/s; credit-based burst to 600 IOPS / 150 MB/s for up to 30 min (free, on by default).
    D2s_v6 VM limit: 3,750 IOPS / 106 MBps uncached, 8 data disks, so **the disk is the limit, not the VM**.
  - **Host caching: None** (Samir, 2026-11-26). Microsoft: "None for write-only and write-heavy disks", ReadOnly for
    read-heavy, ReadWrite only if the application handles writing cached data to disk itself. Splunk indexing is
    write-heavy, and Dsv6 lists caching as supported but publishes no cached limits. The docs disagree on the portal
    default, so it is set explicitly and checked with `az vm show`.
  - Changing caching later detaches and reattaches a data disk (no VM restart): stop splunkd and unmount first.
  - Sources: <https://learn.microsoft.com/en-us/azure/virtual-machines/disks-types>,
    <https://learn.microsoft.com/en-us/azure/virtual-machines/disk-bursting>,
    <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv6-series>,
    <https://learn.microsoft.com/en-us/azure/virtual-machines/premium-storage-performance>,
    <https://learn.microsoft.com/en-us/azure/virtual-machines/disks-performance>
    (all checked 2026-11-26)
- Growing later: expand the disk in Azure, then the partition and `xfs_growfs`. TODO (phase 2): verify the steps
  when needed.
- Indexers (Phase 3–4) start from this pattern. Sizes are decided then.

### Sources (verified 2026-11-26 via docs-verifier)
- Splunk system requirements (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises>
- Splunk reference hardware (10.6): <https://help.splunk.com/en/splunk-enterprise/get-started/deployment-capacity-manual/10.6/performance-reference/reference-hardware>
- Set limits on disk usage (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/manage-index-storage/set-limits-on-disk-usage>
- server.conf spec (10.6.1): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/server.conf>
- Install on Linux (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/install-on-linux>
- Expand virtual hard disks on a Linux VM: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/expand-disks>
- Attach a data disk (portal), fstab: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/attach-disk-portal>
- NVMe on Linux VMs (device names): <https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-linux>

### Related
- ADRs: ADR-026, ADR-036, ADR-038, ADR-040

## ADR-040: Splunkd.service customizations: one systemd drop-in

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- Splunk 10.6 `enable boot-start -systemd-managed 1 -user splunk` writes `/etc/systemd/system/Splunkd.service`:
  - `[Unit]`: only `After=network-online.target` and `Wants=network-online.target`.
  - `[Service]`: `LimitNOFILE=65536`, `LimitRTPRIO=99`, `MemoryMax=…`. No `LimitNPROC`, `LimitDATA`, `LimitFSIZE` or
    `TasksMax`.
  - The page says to change limits by updating the unit file, and that disabling and re-enabling boot-start writes it
    again (its own way to change `MemoryMax`). It doesn't mention drop-ins. Required properties must not change; no
    `RemainAfterExit=yes` or `ExecStop`.
- Splunk 10.6 ulimit minimums: open files 64000, user processes 16000, file size unlimited; data segment = the most
  RAM Splunk may use. Under systemd: `LimitNOFILE`, `LimitNPROC`, `LimitDATA`, `LimitFSIZE=infinity`, and `TasksMax`
  aligned with `LimitNPROC`. splunkd reports its ulimits in `splunkd.log` at every start.
- systemd 252:
  - Unset limits fall back to `DefaultLimit*` in systemd-system.conf. Upstream documents `DefaultTasksMax` as 15% of a
    kernel limit, but `splk-sa-01` (Rocky 9.9, 8 GB, read 2026-11-26) shows `DefaultLimitNPROC=30359`,
    `DefaultTasksMax=48574` (80% of `kernel.threads-max` 60718) and `DefaultLimitNOFILE=524288` (hard). So RHEL 9's
    defaults are already above Splunk's 16000; upstream's 15% would give about 9100 here.
  - `RequiresMountsFor=` adds `Requires=` + `After=` on the mount units for the path. Shutdown uses the reverse order;
    a unit whose required unit failed is not started.
  - `nofail` (ADR-039): the mount is only *wanted* by `local-fs.target` and not ordered before it. With the generated
    unit, nothing orders `Splunkd.service` against `/opt/splunk` (inference from the two pages).
  - Drop-ins (`<unit>.d/*.conf`) are parsed after the main unit and take precedence. They are separate files, so a
    rewrite of the main unit leaves them in place (inference).
  - fstab alternative: `x-systemd.required-by=` (no ordering; drops the automatic `local-fs.target` dependencies) plus
    `x-systemd.before=`.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: one drop-in `Splunkd.service.d/lab-splunkd.conf`** | systemd's documented override mechanism; survives boot-start re-runs; one small file, kept in the repo; `systemctl cat` shows it | Splunk's page says "update the unit file" and doesn't mention drop-ins; one more file to know about |
| B: edit the generated `Splunkd.service` | What the Splunk page literally says | Lost silently when boot-start is re-enabled (and possibly on upgrade); our edits mixed into Splunk's file |
| C: fstab `x-systemd.required-by=` + `x-systemd.before=`, limits in a drop-in | The mount owns the dependency | Two files; a Splunk unit name in fstab; drops the automatic `local-fs.target` dependencies; no gain |
| D: leave the defaults | Nothing to maintain | No ordering against the mount (shutdown can unmount under a running splunkd); limits depend on distro defaults (RHEL 9 above 16000, upstream's 15% below) |

### Decision
**A** (Samir, 2026-11-26), for `splk-sa-01` and as the default for every Splunk Enterprise node with the ADR-039 disk
layout. Repo copy: [`splunk/install/systemd/Splunkd.service.d/lab-splunkd.conf`](../splunk/install/systemd/Splunkd.service.d/lab-splunkd.conf).

```ini
# splk-sa-01: /etc/systemd/system/Splunkd.service.d/lab-splunkd.conf
[Unit]
RequiresMountsFor=/opt/splunk

[Service]
LimitNPROC=16000
TasksMax=16000
LimitFSIZE=infinity
```
- Only adds settings; none of Splunk's required properties change.
- `LimitNPROC`/`TasksMax` are pinned at Splunk's 16000 **on purpose** (Samir, 2026-11-26), although RHEL 9's defaults
  on an 8 GB node are higher (30359 / 48574): the file states what Splunk gets, independent of distro defaults. No
  practical effect on a 2-vCPU node.
- `LimitNOFILE`: the generated 65536 is above 64000, so it isn't repeated.
- `LimitDATA`: not set; the generated `MemoryMax` caps memory. Check the effective value after the install.

### Consequences
- Created right after `enable boot-start` (runbook section 3), then `systemctl daemon-reload`.
- Verify: `systemctl cat Splunkd` (unit + drop-in);
  `systemctl show Splunkd -p RequiresMountsFor -p LimitNPROC -p TasksMax -p LimitNOFILE -p LimitFSIZE -p LimitDATA`;
  the ulimit lines in `splunkd.log` after the first start.
- Boot without the data disk: the mount fails, so `Splunkd.service` is not started (dependency failure). This closes
  the ADR-039 TODO. How long systemd waits for a missing device (`x-systemd.device-timeout=`) isn't stated on the v252
  pages: not verified.
- Shutdown: splunkd stops before `/opt/splunk` is unmounted.
- After any boot-start re-run or upgrade: check that `systemctl cat Splunkd` still shows the drop-in and that the
  generated `LimitNOFILE` is still ≥ 64000.
- TODO (phase 2): decide the same for the Universal Forwarder when we install one (its own unit and path).

### Sources (verified 2026-11-26 via docs-verifier)
- Splunk 10.6, run as a systemd service (page updated 2026-09-09): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service>
- Splunk 10.6 system requirements (ulimits): <https://help.splunk.com/en/splunk-enterprise/get-started/install-and-upgrade/10.6/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises>
- Splunk 10.6, ulimit errors in splunkd.log: <https://help.splunk.com/en/splunk-enterprise/administer/troubleshoot/10.6/system-administration-problems/i-get-errors-about-ulimit-in-splunkd.log>
- Splunk 10.6, upgrade on UNIX (unit file not mentioned): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/upgrade-or-migrate-splunk-enterprise/upgrade-on-unix>
- systemd 252: [systemd.unit(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.unit.html),
  [systemd.mount(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.mount.html),
  [systemd.exec(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.exec.html),
  [systemd-system.conf(5)](https://www.freedesktop.org/software/systemd/man/252/systemd-system.conf.html),
  [systemd.resource-control(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.resource-control.html),
  [systemctl(1)](https://www.freedesktop.org/software/systemd/man/252/systemctl.html)

### Related
- ADRs: ADR-005, ADR-006, ADR-036, ADR-039 · Issues: none

## ADR-041: THP off via systemd-tmpfiles

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- Splunk 10.6 known issue: *"Either combination of having THP or direct memory compaction turned on can severely
  degrade performance."* *"Where possible, turn off THP…"* for all machines that run Splunk software. No method given.
- `splk-sa-01` (Rocky 9.9, kernel 5.14.0-741.el9_9, read 2026-11-26): `enabled [always]`, `defrag [madvise]` (RHEL
  default), no `transparent_hugepage=` on the kernel line, **tuned not installed**.
- Kernel doc (transhuge): the `transparent_hugepage=` boot argument sets only `enabled`; there is none for `defrag`.
  Changes "only affect future behavior". khugepaged "will be automatically shutdown" with `never`. Newer kernels
  (current doc) can still collapse pages through `MADV_COLLAPSE` even with every control at `never`; whether this RHEL
  kernel has that backported is not verified.
- tmpfiles.d(5) v252: type `w` = *"Write the argument parameter to a file, if the file exists"*; `--create` acts on
  it; the man page uses it on `/proc/sys/…`. Upstream `systemd-tmpfiles-setup.service` (v252) runs
  `--create --remove --boot` before `sysinit.target`; services with default dependencies start after `sysinit.target`.
- TuneD: `[vm] transparent_hugepages` and `transparent_hugepage.defrag`; it ignores its `enabled` value when the kernel
  line sets one, but can still change `defrag`.
- Red Hat's own RHEL 9 guidance: not verified (docs.redhat.com returned 403).
- The 9.x video course Samir took uses a SysV init script copied from Couchbase's docs: same two knobs, legacy
  mechanism (Debian `update-rc.d`, ordered before Couchbase, not Splunk).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: tmpfiles.d file with two `w` lines** | Both knobs Splunk names; no reboot, no package; applied before every normal service at boot; declarative, one file in the repo | Generic systemd mechanism, not a THP-specific vendor instruction; switches at early boot, not from kernel start (irrelevant for splunkd) |
| B: kernel argument `transparent_hugepage=never` (grubby) | Kernel-level from the first instant; TuneD can't override it; khugepaged stops | `enabled` only (`defrag` stays `madvise`); needs a reboot; inheritance by new kernels unverified |
| C: custom TuneD profile | Red Hat's tuning framework; both knobs; no reboot | Adds a package and a daemon the image doesn't ship; `virtual-guest` changes other sysctls; start order vs Splunkd not guaranteed |
| D: oneshot systemd unit (or the course's SysV script) | Both knobs; explicit `Before=` ordering | Custom code where a declarative line does the same |

### Decision
**A** (Samir, 2026-11-26), for every Splunk Enterprise node. Repo copy:
[`splunk/install/tmpfiles.d/lab-thp.conf`](../splunk/install/tmpfiles.d/lab-thp.conf).

```
# splk-sa-01: /etc/tmpfiles.d/lab-thp.conf   (root:root, 0644)
w      /sys/kernel/mm/transparent_hugepage/enabled  -    -    -     -   never
w      /sys/kernel/mm/transparent_hugepage/defrag   -    -    -     -   never
```

### Consequences
- Applied on `splk-sa-01` 2026-11-26 with `sudo systemd-tmpfiles --create /etc/tmpfiles.d/lab-thp.conf`: both files
  show `[never]`. Reboot test passed the same day (boot 4): both still `[never]`.
- THP must be off before splunkd starts (only future allocations change); boot order guarantees it.
- After the install, look for a THP line in `splunkd.log` (that splunkd logs it is only community-reported).
- If tuned is ever installed, re-check `defrag`: a profile can change it.
- TODO (phase 2): decide for a Linux Universal Forwarder host when we install one (Splunk says "all machines that run
  Splunk software").

### Sources (verified 2026-11-26 via docs-verifier)
- Splunk 10.6, THP known issue: <https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/known-issues-for-this-release/transparent-huge-memory-pages-and-splunk-performance>
- Kernel transhuge: <https://www.kernel.org/doc/html/v5.14/admin-guide/mm/transhuge.html> (5.14),
  <https://docs.kernel.org/admin-guide/mm/transhuge.html> (current)
- systemd 252: [tmpfiles.d(5)](https://www.freedesktop.org/software/systemd/man/252/tmpfiles.d.html),
  [systemd-tmpfiles(8)](https://www.freedesktop.org/software/systemd/man/252/systemd-tmpfiles.html),
  [systemd.service(5)](https://www.freedesktop.org/software/systemd/man/252/systemd.service.html),
  [systemd.special(7)](https://www.freedesktop.org/software/systemd/man/252/systemd.special.html),
  [bootup(7)](https://www.freedesktop.org/software/systemd/man/252/bootup.html),
  [systemd-tmpfiles-setup.service (v252 source)](https://raw.githubusercontent.com/systemd/systemd/v252/units/systemd-tmpfiles-setup.service)
- TuneD manual: <https://tuned-project.org/docs/manual.html>; vm plugin source:
  <https://github.com/redhat-performance/tuned/blob/master/tuned/plugins/plugin_vm.py>

### Related
- ADRs: ADR-005, ADR-006, ADR-040 · Issues: none

## ADR-042: Time sync: keep the PHC refclock, allow clock steps at any time

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- Splunk 10.6 (indexer cluster, distributed search, SHC requirement pages): *"It is important that you synchronize the
  system clocks on all machines… For most environments, Network Time Protocol (NTP) is the best approach."* Nothing
  specific to a standalone instance; needed from Phase 3 anyway.
- Microsoft (Azure time sync for Linux): chrony with `refclock PHC /dev/ptp_hyperv poll 3 dpoll -2 offset 0 stratum 2`
  (always the `/dev/ptp_hyperv` symlink) and `makestep 1.0 -1`.
- `splk-sa-01` (RESF image, chrony 4.8, read 2026-11-26): the refclock line is **already there**; `/dev/ptp_hyperv →
  ptp0`, `clock_name` `hyperv`; `#* PHC0` selected; the Rocky NTP pool as extra sources; `makestep 1.0 3`.
- chrony 4.8 docs: `makestep` steps *"only if there were no more clock updates since chronyd was started than the
  specified limit. A negative value disables the limit."* Caution: it is *"desirable to step the system clock only on
  boot, before starting programs that rely on time advancing monotonically"*.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: keep the image's config, change `makestep 1.0 3` → `makestep 1.0 -1`** | The platform vendor's guidance for Azure; a large offset after host maintenance is corrected at once, so Splunk timestamps aren't skewed while chrony catches up | Edits a distro file; a step can move time backwards (chrony's caution) |
| B: keep the image as is | No change | After the first updates, offsets are only slewed (corrected gradually) |

### Decision
**A** (Samir, 2026-11-26), for every lab VM that runs Splunk. `/etc/chrony.conf` is edited in place with a dated backup
(`/etc/chrony.conf.bak-YYYY-MM-DD`); the PHC refclock and pool lines stay as the image ships them.

### Consequences
- Backward steps: as Claude understands Azure maintenance (not re-verified this session), the usual cause of a > 1 s
  offset is the VM being paused, which leaves the guest clock behind, so the step goes forward. A backward step needs
  the clock > 1 s ahead (rare).
- The pool sources need outbound UDP 123 through the NAT gateway (ADR-023); it works (`reach 377`).
- Check: `chronyc sources` (`#* PHC0`), `chronyc tracking` (`Reference ID … PHC0`, `Leap status : Normal`).
- Applied on `splk-sa-01` 2026-11-26: `diff` shows only line 13 changed. Right after `systemctl restart chronyd` an
  internet server was selected first (`#? PHC0`, `Reach 3`: too few samples yet); after the reboot test `#* PHC0`,
  `Reach 377`.

### Sources (verified 2026-11-26 via docs-verifier)
- Azure time sync for Linux VMs: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/time-sync>
- chrony 4.8: [chrony.conf(5)](https://chrony-project.org/doc/4.8/chrony.conf.html),
  [chronyc(1)](https://chrony-project.org/doc/4.8/chronyc.html)
- Splunk 10.6 clock sync: [indexer cluster requirements](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/deploy-the-indexer-cluster/system-requirements-and-other-deployment-considerations-for-indexer-clusters),
  [distributed search requirements](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-distributed-search/system-requirements-and-other-deployment-considerations-for-distributed-search),
  [SHC requirements](https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/deploy-search-head-clustering/system-requirements-and-other-deployment-considerations-for-search-head-clusters)

### Related
- ADRs: ADR-023, ADR-025, ADR-036 · Issues: none

## ADR-043: Splunk service account: system user with home /opt/splunk

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- Splunk 10.6: running as root is deprecated since 10.0.0 and blocked by default since 10.2. Install on Linux (tar
  section): *"Splunk Enterprise does not create the splunk user"*; create it before installing. Non-root page: bare
  `groupadd splunk` / `useradd splunk`, then install, *"Do not start Splunk Enterprise yet"*, `chown -R splunk:splunk
  $SPLUNK_HOME`, start. systemd page: `-user`/`-group` are "optional but recommended".
- Not documented in 10.6: whether the RPM creates the user, account type, home directory, login shell.
- Rocky 9 `/etc/login.defs` on `splk-sa-01`: `SYS_UID_MIN 201`, `SYS_UID_MAX 999`, `USERGROUPS_ENAB yes`, so `useradd`
  also creates a same-name group and a bare `useradd` after `groupadd` would clash (inference, not tested).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: system account, home `/opt/splunk`, bash** | Service account (system UID, no password aging, locked password, no SSH key); `sudo -iu splunk` for admin work; CLI dotfiles stay with Splunk on the data disk; no stray `/home/splunk` | Home = `$SPLUNK_HOME` mixes a few dotfiles into Splunk's tree |
| B: Splunk's page literally (`groupadd` + `useradd -g splunk splunk`) | Closest to the doc | Regular UID and password aging for a service account; needs `-g` on RHEL |
| C: system account with `/sbin/nologin` | Most locked down; `sudo -u splunk <cmd>` still works | No `sudo -iu splunk` shell; every CLI call needs the prefix |

### Decision
**A** (Samir, 2026-11-26), for every Splunk Enterprise node. These are lab choices, not Splunk guidance.
```bash
# <vm-name>: before the RPM install
sudo useradd --system --user-group --home-dir /opt/splunk --no-create-home \
  --shell /bin/bash --comment "Splunk Enterprise" splunk
```

### Consequences
- `splk-sa-01` (2026-11-26): `uid=994(splunk) gid=993(splunk)`, home `/opt/splunk`, `/bin/bash`, `passwd -S` → `LK`,
  aging `-1`.
- `chown -R splunk:splunk /opt/splunk` comes after the RPM install and before the first start (runbook section 3).
  Before installing, `rpm -qp --scripts <rpm>` shows whether the RPM's scriptlets touch the user.
- UIDs/GIDs can differ per node (assigned from the system range at creation). Fine without shared storage; revisit if
  that changes.
- TODO (phase 6): `/sbin/nologin` as a hardening candidate.

### Sources (verified 2026-11-26 via docs-verifier)
- Install on Linux (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/install-on-linux>
- Run as a different or non-root user (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/run-splunk-enterprise-as-a-different-or-non-root-user>
- Run as a systemd service (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service>
- Deprecated features (10.6): <https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/deprecated-features>
- About upgrading to 10.6: <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/upgrade-or-migrate-splunk-enterprise/about-upgrading-to-10.6-read-this-first>

### Related
- ADRs: ADR-039, ADR-040 · Issues: none

## ADR-044: Host firewall: firewalld on every Splunk node, zone trimmed to ssh

- **Date:** 2026-11-26 · **Status:** Accepted · **Phase:** 2

### Context
- ADR-006, ADR-024 and `network.md` assumed Rocky 9 ships firewalld enabled. **The RESF Azure image doesn't ship it**
  (`rpm -q firewalld` on `splk-sa-01`, 2026-11-26).
- NSGs filter at the subnet edge (ADR-024). Tailnet traffic arrives SNATed from `gw-01` 10.10.5.10 (ADR-028), so an NSG
  sees one trusted source for every tailnet device.
- Installed on `splk-sa-01`: firewalld 1.3.4 (el9_8) with nftables. Default zone `public`: services `cockpit
  dhcpv6-client ssh`. cockpit is **not installed** (port 9090 open, nothing listening); the VNet is IPv4-only; firewalld
  has no predefined Splunk service.
- The Azure VM agent stayed `Ready` after firewalld started (outbound connections and their replies are allowed).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: firewalld on every Splunk node** | Defense in depth (subnet edge + host); only deliberately opened ports reachable, whatever Splunk listens on; matches the plan in ADR-006/024; travels with the host | A package install per node; every port opened in two places (two layers to debug) |
| B: NSGs only | One place per port | No host-level filter for traffic an NSG lets through; leaves the ADR-024 plan |
| C: defer to Phase 6 | Fewer moving parts now | Retrofitting about 10 nodes later; "worked without a firewall, breaks with it" arrives late |

Zone sub-choice: **trim `public` to `ssh`** (least privilege; nothing exposed silently if a package later pulls in
cockpit) vs keep the RHEL default.

### Decision
**A, with the zone trimmed to `ssh`** (Samir, 2026-11-26), for every Splunk node. `gw-01` (not a Splunk node) is out
of scope.
```bash
# <vm-name>: install, check offline BEFORE starting (ssh must be listed), start, trim
sudo dnf install -y firewalld
sudo firewall-offline-cmd --list-all
sudo systemctl enable --now firewalld
sudo firewall-cmd --permanent --zone=public --remove-service=cockpit --remove-service=dhcpv6-client
sudo firewall-cmd --reload
```

### Consequences
- `splk-sa-01` (2026-11-26): `public (active)`, `interfaces: eth0`, services `ssh`; survived the reboot test (boot 4).
- Every Splunk port is opened in firewalld **and** the NSG; `network.md`'s port table has a firewalld column. Port 8000
  for the standalone is opened at install (runbook section 3). Service files vs `--add-port`: decided in **ADR-045**
  (custom service files, 2026-11-27).
- Done 2026-11-27: `ss -tlnp` after the first start (ADR-045 context, `network.md`). 10.6 also listens on
  `0.0.0.0:5432` (Postgres sidecar); firewalld blocks it.
- Lockout safety: always check the zone offline before starting firewalld; break-glass is the Azure serial console.
- Re-add `dhcpv6-client` if the VNet ever gets IPv6.
- `gw-01`: Tailscale forwarding and firewalld interact (masquerade, Tailscale KB 1019); decide in Phase 6 if ever.
- TODO (phase 6): automate the install (cloud-init or Terraform).

### Sources
- Observed on `splk-sa-01` 2026-11-26 (outputs in the session 12 journal and runbook section 2).
- firewalld documentation: <https://firewalld.org/documentation/> (URL to verify)
- Azure serial console for Linux: <https://learn.microsoft.com/en-us/troubleshoot/azure/virtual-machines/linux/serial-console-linux> (URL to verify)

### Related
- ADRs: ADR-006, ADR-024, ADR-028, ADR-036, ADR-045 · Issues: none

## ADR-045: firewalld: one custom service file per Splunk port role

- **Date:** 2026-11-27 · **Status:** Accepted · **Phase:** 2

### Context
- ADR-044 left open how Splunk ports are opened in firewalld. The first one is Splunk Web (TCP 8000) on `splk-sa-01`.
- firewalld ships no Splunk service (`firewall-cmd --get-services` on `splk-sa-01`; the upstream `config/services`
  list on `main`).
- More Splunk ports follow in Phases 3–5 (8089, 9997, 8088, indexer and SHC replication, syslog on the HF), on about
  10 nodes in several roles.
- 10.6 listens on more than the documented ports: after the first start `ss -tlnp` showed `postgres` on
  `0.0.0.0:5432` (storage sidecar) next to splunkd's 8000 and 8089. Every open port must be a deliberate choice.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: custom service files** `/etc/firewalld/services/splunk-<role>.xml`, source in `splunk/install/firewalld/` | `--list-services` reads as intent (`splunk-web ssh`); one reviewed definition reused on every node; diffable in git; easy to automate in Phase 6 | One file per service; a `--reload` before a new file can be used; changes go through the repo |
| B: `--add-port=<port>/tcp` per node | One command, nothing to copy | `--list-ports` shows bare numbers; nothing in the repo to compare nodes against; drift across ~10 nodes is harder to spot |

### Decision
**A** (Samir, 2026-11-27). Names follow `splunk-<role>`; the first is `splunk-web` (TCP 8000), repo
[`splunk-web.xml`](../splunk/install/firewalld/splunk-web.xml).
```bash
# <vm-name>: copy the repo file to /etc/firewalld/services/ (sudo tee, runbook section 3), then:
sudo firewall-cmd --check-config && echo "config OK"   # stop on any error (ISS-022)
sudo firewall-cmd --reload                               # loads the new definition
sudo firewall-cmd --info-service=splunk-web
sudo firewall-cmd --permanent --zone=public --add-service=splunk-web
sudo firewall-cmd --reload
sudo firewall-cmd --zone=public --list-services        # splunk-web ssh
```
`firewall-cmd --permanent --new-service-from-file=<file>` is the documented alternative to copy + reload.

### Consequences
- `splk-sa-01` (2026-11-27): `splunk-web` = `ports: 8000/tcp`; zone `public` = `splunk-web ssh`; firewalld `running`.
  Splunk Web reachable from the laptop through Tailscale, with the NSG rule `Allow-SplunkWeb-From-Gw` (priority 120).
- Two layers, observed with `firewall-cmd --set-log-denied=unicast` and `journalctl -kf`:
  - Before the NSG rule: browser timeout and **no** firewalld log line. The NSG dropped the SYN before the VM.
  - After it: `filter_IN_public_REJECT: IN=eth0 … SRC=10.10.5.10 DST=10.10.3.21 … TTL=127 … PROTO=TCP … DPT=8000 …
    SYN`. Source = `gw-01` (SNAT); TTL 127 = Windows' 128 minus the `gw-01` hop.
  - The browser still timed out: each source port retransmitted its SYN after 1, 2 and 4 s, so firewalld's ICMP
    reject never came back through `gw-01`/Tailscale. **Behind the subnet router a REJECT looks like a DROP; the host
    log, not the browser error, tells which layer blocked.**
- XML comments are accepted, but must not contain `--` (ISS-022). Always `--check-config` before `--reload`.
- `network.md`'s firewalld column names the service.
- TODO (phase 3): `splunk-mgmt` (8089), `splunk-s2s` (9997), `splunk-hec` (8088) and replication services as the
  roles appear.
- TODO (phase 6): copy and enable the service files by automation.
- Not in the docs: the file-name = service-name rule (observed: `splunk-web.xml` → `splunk-web`), and whether editing
  a service with `firewall-cmd` rewrites the file. Edits go through the repo either way.

### Sources
- Observed on `splk-sa-01` 2026-11-27 (session 13 journal, runbook section 3).
- firewalld.service(5): <https://firewalld.org/documentation/man-pages/firewalld.service.html> (verified 2026-11-27;
  pages follow current upstream, the host runs 1.3.4)
- Directories (`/etc/firewalld` overloads `/usr/lib/firewalld`):
  <https://firewalld.org/documentation/configuration/directories.html> (verified 2026-11-27)
- Add a service: <https://firewalld.org/documentation/howto/add-a-service.html> (verified 2026-11-27)
- firewall-cmd(1) (`--new-service-from-file`, `--check-config`, `--set-log-denied`):
  <https://firewalld.org/documentation/man-pages/firewall-cmd.html> (verified 2026-11-27)
- Zone targets (`default` is like REJECT but allows ICMP): <https://firewalld.org/documentation/zone/options.html>
  (verified 2026-11-27)
- Upstream service definitions: <https://github.com/firewalld/firewalld/tree/main/config/services> (checked through
  the GitHub API listing, 2026-11-27)

### Related
- ADRs: ADR-024, ADR-028, ADR-036, ADR-044, ADR-046 · Issues: ISS-022

## ADR-046: Splunk Web: HTTP for the first login, HTTPS as the first lab_ app

- **Date:** 2026-11-27 · **Status:** Accepted · **Phase:** 2

### Context
- Splunk Web in 10.6 serves plain HTTP by default: `enableSplunkWebSSL` "Default: false" (web.conf 10.6.1).
- Path: laptop →(WireGuard)→ `gw-01` →(plain HTTP inside the VNet)→ `splk-sa-01:8000`. The admin login crosses the
  last hop in clear. No public IPs; the NSG allows 8000 only from `gw-01` (ADR-045).
- The next roadmap item is config layering (apps vs `etc/system/local`, `btool`). No `lab_` app exists yet; where
  standalone apps live in the repo and `default/` vs `local/` (`.claude/rules/splunk-config.md`) are still open.
- HTTPS uses the same port (8000), so firewalld and the NSG don't depend on this choice.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: HTTP for the first login, HTTPS as the first `lab_` app** | Today's goal stays tight; layering is learned on a real setting; HTTPS within a session or two | A short period of cleartext logins on the private VNet hop |
| B: HTTPS now, in an app | Best practice from the first login | Forces the app-layout and `default/`/`local/` decisions today; self-signed certificate warning |
| C: HTTP until Phase 6 | Simplest | Weeks of cleartext logins; the habit carries into Phase 3 nodes |

### Decision
**A** (Samir, 2026-11-27).

### Consequences
- `splk-sa-01` (2026-11-27): Splunk Web on HTTP 8000; first login at `http://splk-sa-01.splunklab.internal:8000`
  ("Not secure" in the browser).
- TODO (phase 2): `enableSplunkWebSSL = true` in the first `lab_` app on `splk-sa-01`, together with the app-layout and
  `default/`/`local/` ADR; check with `splunk btool web list settings --debug`. Until Phase 6 the browser warns about
  Splunk's self-signed certificate.
- No change to ADR-045's `splunk-web` service or the NSG rule.
- TODO (phase 6): certificates from a lab CA for Splunk Web and splunkd, and `cliVerifyServerName` (the CLI warns
  that server hostname validation is off).

### Sources
- web.conf 10.6.1 (`enableSplunkWebSSL`):
  <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/web.conf>
  (verified 2026-11-27)
- Turn on HTTPS encryption for Splunk Web using the web.conf configuration file, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/manage-users-and-security/10.6/secure-communications-between-splunk-web-and-your-browser/turn-on-https-encryption-for-splunk-web-using-the-web.conf-configuration-file>
  (verified 2026-11-28)

### Related
- ADRs: ADR-024, ADR-028, ADR-044, ADR-045, ADR-047 · Issues: none

## ADR-047: Directly installed apps: repo directory splunk/apps/

- **Date:** 2026-11-28 · **Status:** Accepted · **Phase:** 2

### Context
- All Splunk config lives in `lab_` apps (`.claude/rules/splunk-config.md`). The repo has one directory per push
  mechanism: `deployment-apps/` (DS → UFs/HF), `manager-apps/` (CM → peers), `shcluster-apps/` (Deployer → SHC
  members).
- Some instances get their apps from **no** push mechanism: the standalone `splk-sa-01` now (ADR-036), and from Phase 3
  the management nodes' own config (DS, CM, Deployer, LM, MC), placed in their own `$SPLUNK_HOME/etc/apps/`. The repo
  has no home for these.
- The first such app turns on HTTPS for Splunk Web (ADR-046). The 10.6 HTTPS page allows `web.conf` in "a custom
  application directory in the `$SPLUNK_HOME/etc/apps/`"; `web.conf` is evaluated in the global context.
- `default/` vs `local/` inside our apps is a separate decision (still open on 2026-11-28).

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: `splunk/apps/`** → `$SPLUNK_HOME/etc/apps/` | Mirrors the server path, like the other three directories; reused from Phase 3 for the management nodes; not tied to the throwaway host | Nothing deploys it automatically; the README must say so |
| B: `splunk/standalone-apps/` | Obvious in Phase 2 | Name goes stale when `splk-sa-01` is retired (ADR-036); the same need returns on the management nodes under a misleading name |
| C: `splunk/deployment-apps/`, served by the DS later | No new directory | Breaks "DS → UFs/HF only"; no DS exists yet |

### Decision
**A** (Samir, 2026-11-28). `splunk/apps/<app>/` in the repo is copied to `$SPLUNK_HOME/etc/apps/<app>/` by hand (later
by script), owned by `splunk:splunk`. Apps are single-purpose. The first is **`lab_web_ssl`** (Samir, 2026-11-28): it
fits every full instance that runs Splunk Web. Rejected names: `lab_all_web_ssl` ("all" implies forwarders, which have
no Splunk Web), `lab_search_web_ssl` (the CM, DS and MC run Splunk Web too).

### Consequences
- `splunk/README.md` and the splunk-config rule have a row: `splunk/apps/` | by hand / script |
  `$SPLUNK_HOME/etc/apps/` | standalone; from Phase 3 the management nodes' own config.
- Without a push mechanism, drift between the repo and a host shows only through `diff` and `btool --debug`.
  TODO (phase 6): deploy by automation.
- An app needed in two places (e.g. `lab_web_ssl` on the management nodes and, through the deployer, on SHC members)
  would exist twice. TODO (phase 5): decide how to keep one source (script copy vs symlink).
- TODO (phase 6): `lab_web_ssl` gets the lab CA certificate paths; `sslPassword` never goes into the repo. In 10.6 a
  certificate used only for Splunk Web must carry only the "Server Auth" EKU.

### Sources
- Configuration file directories, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-directories>
  (verified 2026-11-28)
- Configuration file precedence, 10.6 (global context; `web.conf` in the global list):
  <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-precedence>
  (verified 2026-11-28)
- Turn on HTTPS encryption for Splunk Web using the web.conf configuration file, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/manage-users-and-security/10.6/secure-communications-between-splunk-web-and-your-browser/turn-on-https-encryption-for-splunk-web-using-the-web.conf-configuration-file>
  (verified 2026-11-28)
- Known issue, 10.6 (Splunk Web certificates and the "Server Auth" EKU):
  <https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/known-issues-for-this-release/third-party-certificate-authorities-cease-issuing-certificates-with-serverauth-and-clientauth-eku-extensions>
  (verified 2026-11-28)

### Related
- ADRs: ADR-036, ADR-046, ADR-048 · Issues: none

## ADR-048: lab_ apps ship settings in default/; local/ stays out of the repo

- **Date:** 2026-11-28 · **Status:** Accepted · **Phase:** 2

### Context
- The splunk-config rule left `default/` vs `local/` open until the first app (ADR-047: `lab_web_ssl`). It also said
  Splunk's base-config apps ship in `local/`: no official page says so (community threads only), so it is no basis.
- No 10.6 product page states a general rule for custom apps. Each push mechanism treats `local/` differently:
  - deployer: `merge_to_default` merges `local/` into `default/`; members' `local/` is left alone
  - agent management (DS): overwrites everything, local content included, unless `excludeFromUpdate`
  - cluster manager: `peer-apps` "gets overwritten in its entirety"; "do not edit" on peers
- Global precedence: `system/local` > every app's `local/` > every app's `default/` > `system/default`. Ties between
  apps go by ASCII order of the app directory name, uppercase first: `Splunk_TA_nix` beats `lab_*` in the same layer.
- UI/CLI edits go to the current app's `local/` or to `etc/system/local`.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **A: `default/`; no `local/` in our apps in the repo** | Matches the deployer's merge model; on a host, a `local/` always means a runtime change, so drift is visible; one convention in all four repo directories | Our `default/` loses to any `local/` and to uppercase-named apps' `default/` |
| B: `local/` for everything | Beats every app's `default/`, `Splunk_TA_*` included | Not in official docs; UI edits rewrite our shipped files in place; the deployer merges it into `default/` on SHC members anyway; reportedly rejected by Cloud vetting (not verified) |
| C: mixed, per app | Precedence where an app needs it | Two conventions; effective values harder to reason about |

### Decision
**A** (Samir, 2026-11-28).
- `lab_` apps ship every setting in `default/`, in every repo directory, and never contain `local/` in the repo.
- On a host, a `local/` file in a `lab_` app (or a matching entry in `etc/system/local`) is a runtime UI/CLI change:
  fold it back into the repo's `default/`, then remove it from the host.
- **Exception:** changes to a **third-party app** (add-on) go in that app's own `local/`, committed with the add-on;
  decided per case and checked with `btool`.

### Consequences
- Every change ends with `splunk btool <conf> list --debug`: anything in a `local/` (incl. what the first start wrote
  to `etc/system/local`) beats our `default/`.
- Drift check on a host: `find $SPLUNK_HOME/etc/apps/lab_* -path '*/local/*'` returns nothing.
- `lab_web_ssl` = `default/app.conf` + `default/web.conf`.
- Phase 3 (DS): a redeploy deletes host-side `local/` content (no `excludeFromUpdate` in our serverclasses), so runtime
  edits on UFs/HF don't survive, by design. Phase 5 (SHC): members' `local/` keeps user and runtime changes.
- The splunk-config rule states this decision and drops the base-config claim; the `splunk/README.md` TODO is gone.
- TODO (phase 2, first add-on): verify in the add-on docs that the add-on's own `local/` is the documented place for
  changes.
- Not verified: Cloud vetting's "Must not include: local directory" (search snippet only; the page body did not load).
  Splunk Cloud is out of scope (ADR-008).

### Sources
- Configuration file precedence, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-precedence>
  (verified 2026-11-28)
- Configuration file directories, 10.6 (UI edits → the app's `local/` or `etc/system/local`):
  <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-directories>
  (verified 2026-11-28)
- Use the deployer to distribute apps and configuration updates, 10.6 (`merge_to_default`):
  <https://help.splunk.com/en/splunk-enterprise/administer/distributed-search/10.6/update-search-head-cluster-members/use-the-deployer-to-distribute-apps-and-configuration-updates>
  (verified 2026-11-28)
- Protect content during app updates, 10.6 (`excludeFromUpdate`):
  <https://help.splunk.com/splunk-enterprise/administer/update-your-deployment/10.6/deploy-apps/protect-content-during-app-updates>
  (verified 2026-11-28)
- Update common peer configurations and apps, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/configure-the-peers/update-common-peer-configurations-and-apps>
  (verified 2026-11-28)
- Manage common configurations across all peers, 10.6:
  <https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/configure-the-peers/manage-common-configurations-across-all-peers>
  (verified 2026-11-28)
- Cloud-ready apps: <https://dev.splunk.com/enterprise/docs/planapps/cloudready> (page body did not load; search snippet
  only, not verified)

### Related
- ADRs: ADR-008, ADR-046, ADR-047 · Issues: none

## ADR-049: Session prep files and a phase progress table at session start and end

- **Date:** 2026-11-28 · **Status:** Accepted · **Phase:** 2

### Context
- After session 14 Samir said they had mostly copy-pasted the session without understanding it (config layering,
  `btool`, the two `lab_` apps). Earlier feedback (sessions 06–07) already asked for the model first, then explained
  commands.
- Samir asked for two changes: see the current phase's progress at the start and the end of every session, and read
  a short pre-class file before each session: the plan, how we'll do it, short theory and 2–3 official doc links.
- Existing session docs: `docs/status.md` (now), `docs/journal/` (what happened), `docs/roadmap.md` (phase items).
  None of them is a pre-read.

### Options considered
| Option | Pros | Cons |
|---|---|---|
| **When A: written at `/session-end` for the next session** | Context is fresh; Samir can read it before sitting down | The plan can change; the file then needs an update |
| When B: written at `/session-start` | Always matches the day's goal | No reading beforehand; every session starts with reading time |
| **Where A: `docs/prep/phase-N/NN-<topic>.md`** | Sorted by phase, then session; pairs with the journal by session number | The date isn't in the name (it is inside the file) |
| Where B: flat `docs/prep/`, journal-style names | Same name as the journal entry | One long list; the date isn't known yet at `/session-end` |
| Where C: top-level `prep/` | More visible, like `notes/` | `notes/` are durable cards; prep files are per session, like the journal in `docs/` |

### Decision
**When A** and **Where A** (Samir, 2026-11-28).
- Template [`docs/templates/session-prep.md`](templates/session-prep.md): header (phase, roadmap items, blueprint,
  goal, lab cost), Theory in 5 minutes, Words to know, Plan (what and how), Think about before we start, Read first
  (2–3 doc links). About one screen.
- Index: [`docs/prep/README.md`](prep/README.md).
- Both session skills show a **phase progress table** for the current phase (`# | Item | Status`, with `✅ done
  (session NN)`, `🔶 partly: <what's left>`, `⬜`, and **next** on the planned items), built from `docs/roadmap.md`.

### Consequences
- `/session-start`: progress table first, then the recap, then the goal from the prep file (updated, with
  **Updated** set, if the plan changes). If no prep file exists, it writes one once the goal is agreed.
- `/session-end`: new steps 9 (progress table) and 10 (prep file for the next session); a few more minutes per session.
- A prep file is a plan, not a record. The journal records what happened.
- Doc links in prep files follow the usual rule: opened and checked, or marked `(URL to verify)`.
- `CLAUDE.md` (session ritual, "where things live") and `.claude/rules/docs-and-notes.md` mention `docs/prep/`.

### Sources
- Samir's request in session 14 (2026-11-28); no external docs.

### Related
- ADRs: ADR-031, ADR-033 · Issues: none
