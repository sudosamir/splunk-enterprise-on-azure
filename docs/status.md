# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-29 (session 15)

## Where we are
- **Phase 2, standalone Splunk: config precedence and `btool` understood (roadmap item 6 done, note reviewed);
  `$SPLUNK_HOME` layout, `splunkd.log`, `_internal` done (item 5 left: CLI basics). Next (session 16): CLI basics,
  then item 7, our first custom index in a new `lab_indexes` app.** Phases 0 and 1 are done.
  - Pre-read for session 16: [`docs/prep/phase-2/16-indexes.md`](prep/phase-2/16-indexes.md) (ADR-049).
  - Done in Phase 2: NAT gateway (ADR-037), `splk-sa-01` + data disk (ADR-038, ADR-039), OS prep (ADR-041 to
    ADR-044), install (ADR-045, ADR-046), reboot test, first `lab_` apps (ADR-047, ADR-048), precedence + `btool`.
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
  · Lab map: [`docs/architecture/lab-map.md`](architecture/lab-map.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–11 done; planned order empty)
- Runbooks: [`add-a-vm.md`](runbooks/add-a-vm.md) (draft), [`splunk-install-rocky.md`](runbooks/splunk-install-rocky.md)
  (sections 1–4 done, draft)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - `nsg-search` has `Allow-SplunkWeb-From-Gw` (priority 120, TCP 8000 from 10.10.5.10; build log entry 11)
  - **NAT gateway `ng-splunklab-gwc`** (StandardV2, idle 4) + `pip-ng-splunklab-gwc` (StandardV2, zone-redundant) on
    `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. Not on `snet-access`.
  - Private DNS zone `splunklab.internal` + link (autoregistration on). Records: `gw-01` 10.10.5.10, `splk-sa-01`
    10.10.3.21 (records disappear while deallocated, come back at start).
  - **`gw-01`: deallocated** (`lab-stop`, session 15, checked). D2s_v6, `resf` 9.9.20261112, 10.10.5.10, Tailscale
    subnet router, auto-shutdown 01:00 UTC+4 (= 21:00 UTC). NIC `gw-01297`, OS disk, `pip-gw-01`.
  - **`splk-sa-01`: deallocated** (`lab-stop`, session 15, checked).
    - D2s_v6, `resf` 9.9.20261112, Trusted launch, `snet-search`, **static 10.10.3.21**, no public IP. VM clock UTC.
    - Data disk `disk-splk-sa-01-data` 64 GiB E6, caching None → `/opt/splunk` XFS (fstab UUID, `nofail`), owner
      `splunk:splunk`. The `splunk` user's home is `/opt/splunk`.
    - OS prep: THP `never`/`never`; chrony `#* PHC0`, `makestep 1.0 -1`; `splunk` uid 994 / gid 993; firewalld zone
      `public` = **`splunk-web ssh`**. Journal is persistent.
    - **Splunk Enterprise 10.6.2.5** (RPM) in `/opt/splunk`: `Splunkd.service` enabled, `User=splunk`, drop-in
      `lab-splunkd.conf`; admin user `admin`; **Splunk Web HTTPS on 8000** (default certificate, issuer
      `SplunkCommonCA`, until 2029-11-26); KV store `ready`. Reboot-tested.
    - Apps from the repo (`splunk/apps/`, by hand): **`lab_web_ssl`**, **`lab_alert_email`**. Session 15's throwaway
      `lab_test` was deleted (restart done; `_configtracker` shows the deletes). Bell empty.
    - Health report: IOWait red for a few minutes after each start (expected; `sizing.md`); yellow icon seen in
      session 15 (not checked).
    - Installer (1.8 GB) and `.sha512` still in `~labadmin/splunk-install/` on the OS disk.
  - Budget `budget-splunklab-monthly` **€100**; `NetworkWatcherRG` (auto-created, leave it).
- Access: WSL `ssh splk-sa-01`; MobaXterm by FQDN (ISS-021); laptop aliases `lab-start`/`lab-status`/`lab-stop`.
  Splunk Web: **`https://splk-sa-01.splunklab.internal:8000`** (certificate warning expected).
- Tailscale: unchanged (policy from [`policy.hujson`](../infra/tailscale/policy.hujson); `gw-01` = `tag:subnet-router`).
- vCPU usage: **4 of 33** (Dsv6 4 of 10; checked 2026-11-29). Running VMs: none.

## Done recently (2026-11-28/29, session 15)
- `$SPLUNK_HOME` tour: `etc/` is 2 GB of app code (`.conf` files 2.1 MB); role folders; app layout; `system/local`
  partly rewritten by Splunk at start; index folders vs index names; the admin logs.
- `splunkd.log` line anatomy; WARN/ERROR grouped by component in `_internal` (baseline noise parked).
- Precedence on real config with `btool --debug`: merge per key, `[default]` stanza, empty value counts; the three
  settings; `default/` → `local/` experiment on the login page (btool at once, browser after restart);
  `_configtracker` caught every hand change. Note `config-files-precedence` **Reviewed**; blueprint 3 Covered.
- Mentoring rule: Checks as a/b/c/d, only on what was explained (no guessing); show and explain.

## Next steps
**Working style** (Samir's feedback, sessions 06–07, 14, 15): picture first, say what each step is for, Samir runs the
commands, Claude explains the output. **One new idea per turn**, small blocks, a real `sleep` where a pause is needed.
Checks as **a/b/c/d**, only on what was already explained: **no guessing games**. A real change to watch beats a
tour of outputs. No "write it yourself" drills. Permission prompts: "Yes" once, not "always allow" (ISS-020).
1. **Session 16:** CLI basics (closes item 5), then item 7: `lab_indexes` app with our first custom index, buckets on
   disk, retention/size settings, `btool` (prep file).
2. Exam practice for blueprint section 3 (5 questions; then tick Exam-ready).
3. Samir: review the drafts with 3 questions each: notes `nat-gateway`, `cloud-init-custom-data`, `data-disks`,
   `time-sync-chrony`, `splunk-os-prep`, `firewalld`, `splunk/install-and-first-start`; runbooks `add-a-vm`,
   `splunk-install-rocky`.
4. Runbook `splunk-install-rocky.md`: section "install a `lab_` app" (copy, `chown`, `btool`, restart, `sleep`).
5. Cost (overdue since 2026-11-28): real charge of the StandardV2 IP and the boot-diagnostics storage; November cost.
6. ISS-020: clean up `.claude/settings.local.json`; check whether "always allow" can target `settings.local.json`.
7. Any session that starts a VM ends with `lab-stop` ([runbook](runbooks/lab-start-stop.md)).
8. Later:
   - Health/monitoring session (from session 15): baseline `splunkd.log` noise on `splk-sa-01` (`KVServiceClient`,
     `IntrospectionGenerator:resource_usage`, `HttpClientRequest`, `CalcFieldProcessor`, `SSLCommon`/`SSLOptions`;
     local "didn't send us any data" connections every minute; HEC connections REST call every 5 min), with
     `| cluster showcount=t`; the yellow health icon
   - Unknown folders: `$SPLUNK_HOME/opt/` (478M), `var/packages/`, `var/vcs/`; whether Splunk rewrites
     `system/local` (`passwords.conf`, `restmap.conf`, `web.conf`) at *every* start (one data point so far)
   - Verify in the docs: `_configtracker` scope and delay; btool's stanza prefix match
   - Open from session 14: what used the disk for about 20 min after the 11-27 systemd start; which file the "Enable
     SSL" UI toggle / `splunk enable web-ssl` writes to; plain HTTP on the HTTPS port; what the
     `[expose:tlPackage-…]` stanzas in `etc/system/local/web.conf` do
   - Notes: Splunk disk layout and `minFreeSpace`; health report
   - Verify in the docs: the 10.6 KV store backend (`kvstore-pdl`, postgres sidecar; no `var/lib/splunk/kvstore/`);
     whether postgres (`0.0.0.0:5432`) can bind to localhost and what an SHC needs (Phase 5); XML spec comment rule;
     private DNS records on deallocate/start; how long Azure waits on a deallocate (ISS-017: Splunk needs 9 s today);
     an Azure VM can't be renamed (ADR-036); firewalld docs index (ADR-044); add-on `local/` guidance (ADR-048)
   - `splk-sa-01`: delete `~labadmin/splunk-install/` (1.8 GB on the 10 GB OS disk) once no reinstall is planned
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command`; re-check of build log entries 1–2
   - Linux UF host: THP (ADR-041 TODO) and its own unit drop-in (ADR-040 TODO)
   - Optional: MobaXterm step in `add-a-vm.md`; aliases line in `lab-start-stop.md`; MobaXterm host-key fingerprint vs
     WSL (`ssh-keygen -l -F splk-sa-01.splunklab.internal`)
   - ISS-002 (optional); Tailscale repo policy vs console; `shellcheck` for the scripts
   - Phase 3: `add-a-vm.md` rollback section when `splk-sa-01` is retired; `sizing.md`: 10.x sidecars (about 2.6 GB
     RAM a minute after start on the standalone); forward `_internal` from every node to the indexers
   - Phase 5: one source for apps needed in two repo directories (ADR-047)
   - Phase 6: `PermitRootLogin no` baseline; `nologin` for `splunk` (ADR-043); automate firewalld (ADR-044, ADR-045)
     and `lab_` app deployment (ADR-047); scripts wait for the port, not the unit state (ISS-023); disable `rpcbind`;
     lab CA certificates for Splunk Web (FQDN in the SAN, "Server Auth" EKU only) and splunkd + `cliVerifyServerName`
     (ADR-046, ADR-047); rotate the lab admin password; NSG protocol case (`TCP` vs `Tcp`) in the Terraform import;
     `azurerm` support for StandardV2 NAT (else `azapi`); Samir previews both diagrams and the scaffold; alert on
     `_configtracker` changes in `system/local` and `local/` folders. Idea (not decided): optional "egress firewall"
     exercise (ADR-023 option B with logging)

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| Dsv6/Dsv7 family quota increase (e.g. 10 → 16 each) | Phase 3 | ADR-026: without it Phase 5 fills both families exactly. Free; admin OK first |
| `splk-mgmt-01/02`, `splk-hf-01`: D2s_v6 vs D2s_v7 | Phase 3 | ADR-026; depends on the quota request |
| Tailscale SNAT revisit (syslog source IPs) | Phase 3 | ADR-028 keeps SNAT on for now; SNAT off needs the /10 UDR test first (`network.md`) |
| HEC location (HF vs indexers) | Phase 3 | |
| Syslog approach on HF (SC4S vs rsyslog/syslog-ng → files → UF/HF) | Phase 3 | |
| RF/SF | Phase 4 | Default RF=3/SF=2 |
| SHC replication port | Phase 5 | |

## Quota & cost snapshot
| Item | Value |
|---|---|
| Regional vCPUs used | 4 / 33 (`gw-01`, `splk-sa-01`, both deallocated; checked 2026-11-29) |
| Dsv6 / Dsv7 family | 4 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Fixed (billing 24/7) | NAT gateway $32.85 + `pip-ng-splunklab-gwc` ≈ $3.65 (unpublished) + `pip-gw-01` $3.65 + disks $7.20 (`gw-01` 1.20, `splk-sa-01` 1.20 + 4.80) + DNS ≈ $0.50 ≈ **$48/month** |
| Compute | $0.121/h per running VM (both: $0.242/h). Session 15: both ran ≈ 4 h (11-28) + ≈ 1 h (11-29) ≈ $1.20 |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: **€100/month** (alerts €50/€80/€100 actual, €100 forecast); expires 2028-10-31 |
