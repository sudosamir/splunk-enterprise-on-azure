# Roadmap

Phases are ordered by **dependency, not by calendar** ([ADR-009](decisions.md#adr-009-phased-build-simplest-first),
[ADR-021](decisions.md#adr-021-learning-approach)). A phase is done when its "done when" criteria hold, not when time runs out.
Blueprint section numbers refer to [`exam/splk-1003-blueprint-map.md`](exam/splk-1003-blueprint-map.md).

| Phase | Name | Status |
|---|---|---|
| 0 | Repo & memory system | Done |
| 1 | Azure foundations | Done (diagram preview open: Phase 6) |
| 2 | Standalone Splunk | Not started |
| 3 | Distributed, non-clustered | Not started |
| 4 | Indexer cluster | Not started |
| 5 | Search head cluster | Not started |
| 6 | Hardening & operations, then IaC | Not started |

---

## Phase 0: Repo & memory system
**Goal:** a repo and Claude Code setup that let any session resume exactly where the last one stopped.
**Prerequisites:** none.
- [x] Planning complete; decisions recorded as ADRs
- [x] Regional vCPU quota raised to 33; old resources deleted
- [x] Tools ready in WSL; SSH key `~/.ssh/splunk-lab`; Developer license on hand
- [x] Private GitHub repo created and cloned
- [x] Scaffold: docs, notes, infra, splunk, scripts, Claude Code rules/skills/agent/settings
- [x] Public-safe check script + pre-commit hook enabled (`git config core.hooksPath .githooks`)
- [x] First commit and push

**Blueprint:** none.
**Done when:** the scaffold is pushed, and in a fresh session `/session-start` produces a correct recap.

---

## Phase 1: Azure foundations
**Goal:** a cheap, segmented, reachable network with nothing exposed publicly, built in the portal and fully documented.
**Prerequisites:** Phase 0.
- [x] Check Cost Management access on this subscription; create a **budget with alert** (€50/month, build log entry 1)
- [x] Decide the **auto-shutdown** approach (per-VM auto-shutdown schedule and/or `scripts/lab-stop.sh`) (ADR-027)
- [x] Confirm naming, tagging, IP plan and admin user (ADR-022 → Accepted)
- [x] Verify current **default outbound access** guidance on Microsoft Learn → outbound-internet ADR (ADR-023)
- [x] Decide **DNS approach** (Azure Private DNS auto-registration vs `/etc/hosts`; no `.local`) → ADR-029
- [x] Private DNS zone `splunklab.internal` + VNet link (autoregistration); tailnet split DNS tested (ADR-029)
- [x] Resource group `rg-splunklab-gwc`
- [x] VNet `vnet-splunklab-gwc` (10.10.0.0/16) + subnets per [`architecture/network.md`](architecture/network.md)
- [x] One NSG per subnet with **explicit** rules; fill the NSG rule matrix in `network.md` (ADR-024, build log entry 4)
- [x] Outbound internet implemented as decided (ADR-023): `pip-gw-01` here; the NAT gateway comes in Phase 2
- [x] `gw-01` image and size decided: `resf:rockylinux-x86_64:9-base` Gen2 (ADR-025), D2s_v6 (ADR-026)
- [x] `gw-01` built: static IP 10.10.5.10, exact image version recorded, agent *Ready*, MANA/NVMe checks (ADR-025;
      agent fixed via ISS-016 / ADR-034)
- [x] Tailnet policy applied from [`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson); save-time tests pass (ADR-032)
- [x] Tailscale subnet router on `gw-01` advertising 10.10.0.0/16 + 168.63.129.16/32; routes approved; laptop joined
- [x] Decide SNAT behavior of the subnet router: keep SNAT on, revisit in Phase 3 (ADR-028)
- [x] Auto-shutdown on `gw-01`; first trigger verified as `PowerState/deallocated` (ADR-027) (2026-11-25, 01:02 UTC+4:
      ISS-017)
- [x] SSH to `gw-01` over the tailnet, key auth only
- [x] `scripts/` lab start/stop/status by tag, always `--subscription "Samir"` (no CLI cost output yet: ISS-014)
      (written 2026-11-24, ADR-035; first real `lab-start` 2026-11-25 and `lab-stop` 2026-11-26)
- [x] Every setting logged in [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md); notes for VNet/NSG/Tailscale
      (re-checked and written 2026-11-24; all 9 notes reviewed by Samir 2026-11-26)

**Blueprint:** none (Azure foundations).
**Done when:**
- From the laptop, SSH to `gw-01` works over the tailnet.
- `gw-01` can run `dnf update`.
- Every resource is tagged and a budget alert exists.
- `lab-stop` leaves 0 running VMs.

---

## Phase 2: Standalone Splunk
**Goal:** learn single-instance Splunk deeply: install, configuration layering, indexes, licensing, users, inputs, parsing.
**Prerequisites:** Phase 1. Standalone VM: **throwaway `splk-sa-01`** (decided 2026-11-26, ADR-036).
- [x] NAT gateway `ng-splunklab-gwc` attached to the Splunk subnets, before the first Splunk VM (ADR-023) (2026-11-26,
  StandardV2, build log entry 8)
- [x] VM + Standard SSD data disk mounted at `/opt/splunk` (ADR-039); mount, fstab, ownership; ADR-034 mask via custom
  data (ADR-038). `splk-sa-01` built, mask verified on boots 2–4, disk mounted (2026-11-26, build log entries 9–10);
  `splunk:splunk` ownership set by the RPM's postinstall script (2026-11-27)
- [x] OS prep: dedicated `splunk` user, THP disabled, ulimits, chrony, host firewall (firewalld) rules (2026-11-26,
  session 12, ADR-041 to ADR-044, reboot-tested). Ulimits via the ADR-040 drop-in, checked on the running splunkd
  (2026-11-27)
- [x] Install Splunk Enterprise 10.6 under `/opt/splunk`; boot-start via systemd (`-systemd-managed 1 -user splunk`)
  (2026-11-27, 10.6.2.5, session 13, runbook section 3; Splunk Web on 8000 via firewalld `splunk-web` + NSG,
  ADR-045/046). Reboot-tested 2026-11-28 (session 14): cold start from deallocated and a warm reboot; mount before
  Splunkd both times; clean SIGINT stop in 9 s (also on the previous `lab-stop` deallocate)
- [ ] Splunk Web / CLI basics; `$SPLUNK_HOME` layout; `splunkd.log`, `_internal`. Session 15: layout, `splunkd.log`
  and `_internal` done; left: CLI basics (`splunk help`, `status`, `show`, `list`), planned for session 16
- [x] Config file layering & precedence; apps vs `etc/system/local`; `btool --debug`. Session 14: first `lab_` apps
  (`lab_web_ssl`, `lab_alert_email`; ADR-047, ADR-048). Session 15 (2026-11-29): precedence and `btool` understood,
  `default/` vs `local/` experiment, `_configtracker`; note
  [`config-files-precedence.md`](../notes/splunk/config-files-precedence.md) reviewed
- [ ] Indexes: create in an app, bucket lifecycle, retention, size limits, `minFreeSpace`
- [ ] License: Developer license on this instance first; license usage, warnings and violations
- [ ] Users, roles, capabilities; native authentication (LDAP vs the GOAD AD: here or in Phase 3)
- [ ] Inputs: monitor, network (TCP/UDP), scripted, HEC, agentless/Windows inputs
- [ ] Data preview, sourcetypes, line breaking, timestamps; props/transforms (masking, routing, nullQueue)
- [ ] Fine-tuning inputs (allow/deny lists, `crcSalt`, `ignoreOlderThan`, `_TCP_ROUTING`, etc.)
- [ ] Universal Forwarder on Linux and Windows (GOAD) → standalone (note: UF service user, verify for 10.6)
- [ ] Notes for each topic

**Blueprint:** 1, 2, 3, 4, 5, 6, 7, 9, 10, 12, 13, 14, 15, 16, 17 (single-instance view).
**Done when:**
- Data from at least one Linux UF and one Windows UF is searchable in custom indexes with correct timestamps and sourcetypes.
- You can explain any setting's effective value with `btool --debug`.
- Each topic has a reviewed note.

---

## Phase 3: Distributed, non-clustered
**Goal:** split roles across instances: distributed search, centralized licensing, monitoring, forwarder management, heavy forwarding.
**Prerequisites:** Phase 2. Quota budget ~9 vCPUs ([`architecture/sizing.md`](architecture/sizing.md)).
- [ ] VMs: `splk-idx-01`, `splk-sh-01`, `splk-mgmt-02`, `splk-hf-01`
- [ ] License Manager on `mgmt-02` (Developer license moved there); all others are license peers
- [ ] Distributed search: `sh-01` → `idx-01` search peer
- [ ] Monitoring Console on `mgmt-02` in distributed mode
- [ ] Deployment Server on `mgmt-02`: server classes, deployment apps (`lab_all_deploymentclient`, `lab_all_forwarder_outputs`, …)
- [ ] HF `hf-01`: decide syslog approach (SC4S vs rsyslog/syslog-ng → files) and HEC location → ADRs
- [ ] Forwarding and load balancing to indexers; parsing on the HF vs on indexers
- [ ] Remote sources over Tailscale: GOAD DC01/DC02/SRV02, VPS (and optionally a cloud endpoint)
- [ ] LDAP authentication against the GOAD AD (if not done in Phase 2)
- [ ] Retire the standalone instance (if throwaway)
- [ ] Notes: distributed search, licensing, DS, MC, HF/syslog

**Blueprint:** 2, 6, 8, 9, 10, 11, 13, 14, 15, 16, 17 (distributed view).
**Done when:**
- All UFs and the HF are managed by the DS.
- The MC shows every instance healthy.
- `sh-01` searches `idx-01`.
- All instances report license usage to the LM.

---

## Phase 4: Indexer cluster
**Goal:** data availability through replication; operate a cluster (not in the SPLK-1003 blueprint; SPLK-2002 territory).
**Prerequisites:** Phase 3. Quota budget ~15 vCPUs.
- [ ] `splk-mgmt-01` as Cluster Manager; `splk-idx-02`, `splk-idx-03` (identical hardware)
- [ ] Decide RF/SF (default RF=3/SF=2) → ADR
- [ ] Peers join; existing `idx-01` becomes a peer (decide how to treat its pre-cluster buckets)
- [ ] `manager-apps` bundle (indexes, props/transforms) pushed from the CM; validate/check-restart flow
- [ ] Indexer discovery for forwarders
- [ ] `sh-01` as a cluster search head
- [ ] Drills: peer failure and bucket fixup, maintenance mode, rolling restart
- [ ] Notes: indexer clustering, bundle push, failure drills

**Blueprint:** 4 (indexes in a cluster context); otherwise SPLK-2002.
**Done when:**
- The cluster meets RF/SF and forwarders use indexer discovery.
- A peer-failure drill is documented end to end.

---

## Phase 5: Search head cluster
**Goal:** search tier availability; deployer workflow; KV store replication.
**Prerequisites:** Phase 4. Quota budget ~19 vCPUs.
- [ ] `splk-sh-02`, `splk-sh-03`; Deployer on `mgmt-01`
- [ ] Choose and document the SHC replication port → ADR
- [ ] Initialize members, bootstrap captain, connect SHC to the indexer cluster
- [ ] Deployer push from `shcluster/apps`
- [ ] KV store in an SHC (verify 10.6 PostgreSQL-backed KV store behavior and ports)
- [ ] Drills: member failure, captain election/transfer
- [ ] Notes: SHC, deployer, KV store

**Blueprint:** none directly (SPLK-2002); reinforces 8 (distributed search).
**Done when:**
- The 3-member SHC is healthy and a deployer push works.
- A captain failover drill is documented.

---

## Phase 6: Hardening & operations, then IaC
**Goal:** run it like production, then make it reproducible.
**Prerequisites:** Phase 5.
- [ ] TLS between components (S2S, splunkd/REST, Splunk Web)
- [ ] Upgrade procedure (rolling, cluster-aware)
- [ ] Backups (`etc/`, KV store) and restore test
- [ ] Troubleshooting playbooks (`splunkd.log`, `_internal`, MC) as runbooks
- [ ] Optional: Claude Code sandboxing for Bash (needs `bubblewrap` + `socat` in WSL2). The sandbox's `denyRead` is the only
  hard block on `secrets/` (ADR-031): consider doing this before real secrets land there. It would also make
  auto-allowing interpreters (`python3`, `awk`, `sed`) reasonable.
- [ ] Terraform rebuild of the whole lab (`infra/terraform/`)
- [ ] Choose an open-source LICENSE for the repo; final public-safe sweep (`scripts/check-public-safe.sh --all`)
- [ ] Samir previews the two diagrams (`network.md`, `topology.md`) and the scaffold (moved from Phase 1, 2026-11-26; the
      9 notes are reviewed)
- [ ] Final portfolio README; make the repo public (`gh repo edit`, explicit OK)

**Blueprint:** review of all sections.
**Done when:**
- The lab can be rebuilt from Terraform plus the repo's Splunk apps.
- The repo is public and passes the public-safe sweep.
