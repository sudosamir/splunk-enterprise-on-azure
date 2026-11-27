# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-27 (session 13)

## Where we are
- **Phase 2, standalone Splunk: Splunk Enterprise 10.6.2.5 runs on `splk-sa-01` under systemd; Splunk Web is reachable
  through Tailscale (HTTP, ADR-046). Next: reboot test with Splunk, then the first `lab_` app (HTTPS) and config
  layering.** Phases 0 and 1 are done.
  - Done: NAT gateway (ADR-037), `splk-sa-01` + data disk (ADR-038, ADR-039), OS prep (ADR-041 to ADR-044), and now
    the install (runbook section 3): RPM verified (SHA-512 + GPG), RPM scripts read (existing `splunk` user reused,
    postinstall chowns `/opt/splunk`), hashed `user-seed.conf`, first start by hand, `enable boot-start
    -systemd-managed 1`, ADR-040 drop-in (limits checked on the running splunkd), port 8000 = NSG rule + firewalld
    `splunk-web` service (ADR-045).
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–11 done; planned order empty)
- Runbooks: [`add-a-vm.md`](runbooks/add-a-vm.md) (draft), [`splunk-install-rocky.md`](runbooks/splunk-install-rocky.md)
  (sections 1–4 done, draft)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - `nsg-search` now also has `Allow-SplunkWeb-From-Gw` (priority 120, TCP 8000 from 10.10.5.10; build log entry 11)
  - **NAT gateway `ng-splunklab-gwc`** (StandardV2, idle 4) + `pip-ng-splunklab-gwc` (StandardV2, zone-redundant) on
    `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. Not on `snet-access`.
  - Private DNS zone `splunklab.internal` + link (autoregistration on). Records: `gw-01` 10.10.5.10, `splk-sa-01`
    10.10.3.21 (records disappear while deallocated, come back at start).
  - **`gw-01`: deallocated** (`lab-stop`, session 13). D2s_v6, `resf` 9.9.20261112, 10.10.5.10, Tailscale subnet router,
    auto-shutdown 01:00 UTC+4 (fired 2026-11-27 21:02 UTC). NIC `gw-01297`, OS disk, `pip-gw-01`.
  - **`splk-sa-01`: deallocated** (`lab-stop`, session 13).
    - D2s_v6, `resf` 9.9.20261112, Trusted launch, `snet-search`, **static 10.10.3.21**, no public IP.
    - Data disk `disk-splk-sa-01-data` 64 GiB E6, caching None → `/opt/splunk` XFS (fstab UUID, `nofail`), owner
      `splunk:splunk` (set by the RPM).
    - OS prep: THP `never`/`never`; chrony `#* PHC0`, `makestep 1.0 -1`; `splunk` uid 994 / gid 993; firewalld zone
      `public` = **`splunk-web ssh`**.
    - **Splunk Enterprise 10.6.2.5** (RPM, build `b07ce3b48d58`) in `/opt/splunk`: `Splunkd.service` enabled,
      `User=splunk`, drop-in `lab-splunkd.conf`; admin user `admin`; Splunk Web HTTP 8000; KV store `ready`
      (`kvstore-pdl`); health report green. Splunk's GPG key `gpg-pubkey-b3cd4420` imported into rpm. Installer (1.8 GB)
      and `.sha512` in `~labadmin/splunk-install/` on the OS disk.
    - Auto-shutdown 01:00 UTC+4. NIC `splk-sa-01650`, OS disk 10 GB.
  - Budget `budget-splunklab-monthly` **€100**; `NetworkWatcherRG` (auto-created, leave it).
- Access: WSL `ssh splk-sa-01` (`~/.ssh/config`); MobaXterm by FQDN (ISS-021); laptop aliases
  `lab-start`/`lab-status`/`lab-stop`. Splunk Web: `http://splk-sa-01.splunklab.internal:8000`.
- Tailscale: unchanged (policy from [`policy.hujson`](../infra/tailscale/policy.hujson); `gw-01` = `tag:subnet-router`).
- vCPU usage: **4 of 33** (Dsv6 4 of 10; checked 2026-11-27). Running VMs: none.

## Done recently (2026-11-27, session 13)
- Splunk 10.6.2.5 installed on `splk-sa-01`, systemd-managed, reached by FQDN through Tailscale.
- ADR-045 (firewalld service files), ADR-046 (HTTP now, HTTPS as the first `lab_` app). ISS-022 (`--` in an XML
  comment). ISS-020 recurrence (xmllint rule, kept by Samir).
- Runbook sections 3–4; `network.md` (8000, KV store, 5432/rpcbind, ICMP); build log entry 11; new note
  `splunk/install-and-first-start`; `firewalld` and `splunk-os-prep` notes updated; `temp/` gitignored.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only. Permission prompts: answer **"Yes" once, not "always allow"**
(ISS-020, also for subagent fetch prompts).
1. Samir: review the drafts: notes `nat-gateway`, `cloud-init-custom-data`, `data-disks`, `time-sync-chrony`,
   `splunk-os-prep`, `firewalld`, **`splunk/install-and-first-start`**; runbooks `add-a-vm`, `splunk-install-rocky`
   (sections 1–4).
2. **Reboot test with Splunk installed** on `splk-sa-01`: Splunkd starts at boot after `opt-splunk.mount`; `systemctl
   status`, `ss -tlnp`, Splunk Web; ulimit lines in `splunkd.log`; read the unread message (bell) in Splunk Web.
3. **First `lab_` app + config layering** (roadmap: "Config file layering & precedence"), docs first. Decide (ADR) where
   standalone apps live in the repo and `default/` vs `local/`; then `enableSplunkWebSSL = true` (ADR-046) and
   `splunk btool web list settings --debug`.
4. Cost (due now, on or after 2026-11-28): real charge of the StandardV2 IP and the boot-diagnostics storage; November
   cost to date.
5. ISS-020: clean up `.claude/settings.local.json` (broad `az vm *`, `az network *`, `az resource *`, `az monitor *`,
   `az consumption *`, `git add *`); check whether "always allow" can target `settings.local.json`.
6. Any session that starts a VM ends with `lab-stop` ([runbook](runbooks/lab-start-stop.md)).
7. Later:
   - Notes: Splunk disk layout and `minFreeSpace`
   - Verify in the docs: the 10.6 KV store backend (`type : Pdl`, Postgres?); whether the storage sidecar's postgres
     (`0.0.0.0:5432`) can bind to localhost, and what an SHC needs (Phase 5); Splunk 10.6 "HTTPS for Splunk Web" page;
     XML spec comment rule; private DNS records on deallocate/start; Azure guest wait vs `TimeoutStopSec=360` (ISS-017);
     an Azure VM can't be renamed (ADR-036); firewalld documentation index page (ADR-044)
   - `splk-sa-01`: delete `~labadmin/splunk-install/` (1.8 GB on the 10 GB OS disk) once no reinstall is planned
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command`; re-check of build log entries 1–2
   - Linux UF host: THP (ADR-041 TODO) and its own unit drop-in (ADR-040 TODO)
   - Optional: MobaXterm step in `add-a-vm.md`; aliases line in `lab-start-stop.md`; MobaXterm host-key fingerprint vs
     WSL (`ssh-keygen -l -F splk-sa-01.splunklab.internal`)
   - ISS-002 (optional); Tailscale repo policy vs console; `shellcheck` for the scripts
   - Phase 3: `add-a-vm.md` rollback section when `splk-sa-01` is retired; `sizing.md`: 10.x sidecars (about 2.6 GB
     RAM a minute after start on the standalone)
   - Phase 6: `PermitRootLogin no` baseline; `nologin` for `splunk` (ADR-043); automate firewalld (ADR-044, ADR-045);
     disable `rpcbind`; lab CA certificates for Splunk Web and splunkd + `cliVerifyServerName` (ADR-046); rotate the lab
     admin password; NSG protocol case (`TCP` vs `Tcp`) in the Terraform import; `azurerm` support for StandardV2 NAT
     (else `azapi`); Samir previews both diagrams and the scaffold. Idea (not decided): optional "egress firewall"
     exercise (ADR-023 option B with logging)

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| Repo location for standalone apps; `default/` vs `local/` in our apps | Phase 2 (first `lab_` app, ADR-046) | `.claude/rules/splunk-config.md`; verify against 10.x docs first |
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
| Regional vCPUs used | 4 / 33 (`gw-01`, `splk-sa-01`, both deallocated) |
| Dsv6 / Dsv7 family | 4 / 10 · 0 / 10 (BS: quota 10 but **not deployable**, ISS-012; Bsv2/Basv2/Bpsv2: limit 0) |
| Fixed (billing 24/7) | NAT gateway $32.85 + `pip-ng-splunklab-gwc` ≈ $3.65 (unpublished) + `pip-gw-01` $3.65 + disks $7.20 (`gw-01` 1.20, `splk-sa-01` 1.20 + 4.80) + DNS ≈ $0.50 ≈ **$48/month** |
| Compute | $0.121/h per running VM (both: $0.242/h). Session 13: both ran ≈ 5.7 h (auto-shutdown at 01:02 local, restart 02:17–02:22) ≈ $1.40 |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: **€100/month** (alerts €50/€80/€100 actual, €100 forecast); expires 2028-10-31 |
