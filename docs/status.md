# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-26 (session 12)

## Where we are
- **Phase 2, standalone Splunk: OS prep on `splk-sa-01` done; next is the Splunk 10.6 install.** Phases 0 and 1 are
  done.
  - Done: NAT gateway StandardV2 (ADR-037), `splk-sa-01` with the mask via custom data (ADR-038), `/opt/splunk` data
    disk (ADR-039), OS prep (ADR-041 THP via tmpfiles, ADR-042 chrony `makestep 1.0 -1`, ADR-043 `splunk` system
    account, ADR-044 firewalld trimmed to `ssh`), reboot-tested on boot 4.
  - Applied at install (by design): the ADR-040 drop-in (`RequiresMountsFor`, limits), `chown -R splunk:splunk
    /opt/splunk`, port 8000 (firewalld + NSG).
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–10 done; planned order empty)
- Runbooks: [`add-a-vm.md`](runbooks/add-a-vm.md) (draft), [`splunk-install-rocky.md`](runbooks/splunk-install-rocky.md)
  (sections 1–2 done)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - **NAT gateway `ng-splunklab-gwc`** (StandardV2, idle 4) + `pip-ng-splunklab-gwc` (StandardV2, zone-redundant) on
    `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. Not on `snet-access`.
  - Private DNS zone `splunklab.internal` + link (autoregistration on). Records: `gw-01` 10.10.5.10, `splk-sa-01`
    10.10.3.21 (records disappear while deallocated, come back at start).
  - **`gw-01`: deallocated** (`lab-stop`, session 12). D2s_v6, `resf` 9.9.20261112, 10.10.5.10, Tailscale subnet router,
    auto-shutdown 01:00 UTC+4. NIC `gw-01297`, OS disk, `pip-gw-01`.
  - **`splk-sa-01`: deallocated** (`lab-stop`, session 12).
    - D2s_v6, `resf` 9.9.20261112, Trusted launch, `snet-search`, **static 10.10.3.21**, no public IP. Mask verified
      boots 1–4.
    - Data disk `disk-splk-sa-01-data` 64 GiB E6, caching None → `/opt/splunk` XFS (fstab UUID, `nofail`). Owner root
      until the install.
    - OS prep: THP `never`/`never` (`/etc/tmpfiles.d/lab-thp.conf`); chrony `#* PHC0`, `makestep 1.0 -1`; `splunk`
      uid 994 / gid 993, home `/opt/splunk`, locked; firewalld 1.3.4, zone `public` = `ssh` only.
    - Auto-shutdown 01:00 UTC+4. NIC `splk-sa-01650`, OS disk 10 GB.
  - Budget `budget-splunklab-monthly` **€100**; `NetworkWatcherRG` (auto-created, leave it).
- Access: WSL `ssh splk-sa-01` (`~/.ssh/config`); MobaXterm on Windows: saved session by FQDN
  `splk-sa-01.splunklab.internal`, key read from the WSL path (ISS-021). Laptop aliases `lab-start`/`lab-status`/`lab-stop`.
- Tailscale: unchanged (policy from [`policy.hujson`](../infra/tailscale/policy.hujson); `gw-01` = `tag:subnet-router`).
- vCPU usage: **4 of 33** (Dsv6 4 of 10; checked 2026-11-26). Running VMs: none.

## Done recently (2026-11-26, session 12)
- ADR-040 (Splunkd drop-in), ADR-041 (THP via tmpfiles), ADR-042 (chrony), ADR-043 (`splunk` account), ADR-044
  (firewalld). ISS-021 (MobaXterm short name). ISS-020: 4 more "always allow" rewrites; `github.com` now in ask,
  Windows `.ssh`/`.azure` denied.
- OS prep applied and reboot-tested; runbook section 2 written from real outputs; network.md firewalld column; 3 notes.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only. Permission prompts: answer **"Yes" once, not "always allow"**
(ISS-020, also for subagent fetch prompts).
1. Samir: review the drafts: notes `nat-gateway`, `cloud-init-custom-data`, `data-disks`, `time-sync-chrony`,
   `splunk-os-prep`, `firewalld`; runbooks `add-a-vm`, `splunk-install-rocky` (sections 1–2).
2. **Splunk 10.6 install on `splk-sa-01`** (runbook section 3), docs first: download + checksum, `rpm -qp --scripts`
   (does the RPM touch the `splunk` user?), RPM install, hashed `user-seed.conf` (never committed), `chown -R`,
   `enable boot-start -systemd-managed 1 -user splunk`, ADR-040 drop-in, first start, `ss -tlnp`, port 8000
   (firewalld method decision + `nsg-search` rule, ADR-036).
3. Small checks at the next start: `ping 10.10.3.21` with firewalld running (network.md ICMP row); MobaXterm host-key
   fingerprint vs WSL (`ssh-keygen -l -F splk-sa-01.splunklab.internal`).
4. Cost: on or after 2026-11-28, read the real charge of the StandardV2 IP and the boot-diagnostics storage.
5. ISS-020: clean up `.claude/settings.local.json` (broad `az vm *`, `az network *`, `az resource *`, `az monitor *`,
   `az consumption *`, `git add *`); check in the Claude Code docs whether "always allow" can target
   `settings.local.json` instead of the committed file.
6. Any session that starts a VM ends with `lab-stop` ([runbook](runbooks/lab-start-stop.md)).
7. Later:
   - Notes after the install: Splunk disk layout and `minFreeSpace`
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command`; re-check of build log entries 1–2
   - Verify in the docs: private DNS records on deallocate/start; Azure guest wait vs splunkd stop timeout (ISS-017);
     an Azure VM can't be renamed (ADR-036); firewalld docs (ADR-044, URL to verify)
   - Linux UF host: THP (ADR-041 TODO) and its own unit drop-in (ADR-040 TODO)
   - Optional: MobaXterm step in `add-a-vm.md`; aliases line in `lab-start-stop.md`
   - ISS-002 (optional); Tailscale repo policy vs console; `shellcheck` for the scripts
   - Phase 3: `add-a-vm.md` rollback section when `splk-sa-01` is retired
   - Phase 6: `PermitRootLogin no` baseline; `nologin` for `splunk` (ADR-043); automate firewalld (ADR-044);
     `azurerm` support for StandardV2 NAT (else `azapi`); Samir previews both diagrams and the scaffold. Idea (not
     decided): optional "egress firewall" exercise (ADR-023 option B with logging)

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| firewalld: custom service files vs `--add-port` for Splunk ports | Phase 2 (install, port 8000) | ADR-044 TODO |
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
| Compute | $0.121/h per running VM (both: $0.242/h). Session 12: both ran ≈ 1.3 h |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: **€100/month** (alerts €50/€80/€100 actual, €100 forecast); expires 2028-10-31 |
