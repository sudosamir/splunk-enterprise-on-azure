# Status

> LIVING FILE: replaced (not appended) at every `/session-end`. History lives in `docs/journal/`.
> **Last updated:** 2026-11-26 (session 11)

## Where we are
- **Phase 2, standalone Splunk: `splk-sa-01` built, data disk mounted; next is OS prep.** Phases 0 and 1 are done.
  - Done: NAT gateway StandardV2 (ADR-037), `splk-sa-01` with the mask via custom data (ADR-038, verified on boots 2–3),
    `/opt/splunk` on its own data disk (ADR-039, host caching None).
  - Left on the data disk item: `splunk:splunk` ownership (needs the user from OS prep).
- Roadmap: [`docs/roadmap.md`](roadmap.md) · Decisions: [`docs/decisions.md`](decisions.md) · Issues: [`docs/issues.md`](issues.md)
- Build log: [`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md) (entries 1–10 done; planned order empty)
- Runbooks: [`add-a-vm.md`](runbooks/add-a-vm.md) (draft), [`splunk-install-rocky.md`](runbooks/splunk-install-rocky.md)
  (section 1 done)

## Lab state
- Azure (`rg-splunklab-gwc`), every resource with the ADR-022 tags:
  - `vnet-splunklab-gwc` (10.10.0.0/16; 5 private /24 subnets, each with its NSG; no route tables)
  - **NAT gateway `ng-splunklab-gwc`** (StandardV2, idle 4) + `pip-ng-splunklab-gwc` (StandardV2, zone-redundant) on
    `snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`. Not on `snet-access`.
  - Private DNS zone `splunklab.internal` + link (autoregistration on). Records: `gw-01` 10.10.5.10, `splk-sa-01`
    10.10.3.21. A deallocated VM's record disappears and comes back at start (observed).
  - **`gw-01`: deallocated** (`lab-stop.sh`, session 11). D2s_v6, `resf` 9.9.20261112, 10.10.5.10, Tailscale subnet router,
    auto-shutdown 01:00 UTC+4. NIC `gw-01297`, OS disk, `pip-gw-01`.
  - **`splk-sa-01`: deallocated** (`lab-stop.sh`, session 11).
    - D2s_v6, `resf` 9.9.20261112, Trusted launch (Secure Boot + vTPM), `snet-search`, **static 10.10.3.21**, no public IP.
    - Custom data `rocky9-baseline.yaml` (mask verified: boots 1–3). Root: no LVM, XFS. cloud-init 24.4.
    - Data disk `disk-splk-sa-01-data` 64 GiB E6, LUN 0, caching None → `nvme0n2p1` XFS at `/opt/splunk` (fstab UUID,
      `nofail`, `usr_t`). Owner still root.
    - Auto-shutdown 01:00 UTC+4 (same email as `gw-01`), schedule tagged. NIC `splk-sa-01650`, OS disk 10 GB.
    - SSH: `~/.ssh/config` `Host splk-sa-01` → `splk-sa-01.splunklab.internal`, `labadmin`.
  - Budget `budget-splunklab-monthly` **€100**; `NetworkWatcherRG` (auto-created, leave it).
- Tailscale: unchanged (policy from [`policy.hujson`](../infra/tailscale/policy.hujson); `gw-01` = `tag:subnet-router`).
- vCPU usage: **4 of 33** (Dsv6 4 of 10; checked 2026-11-26). Running VMs: none.

## Done recently (2026-11-26, session 11)
- Budget €100; NAT gateway StandardV2 + V2 IP (GA confirmed; the V2 IP price is still unpublished).
- `splk-sa-01` built (4th attempt: ISS-019, non-ASCII in custom data). First-boot checks, static IP (boot 2), data disk
  mount, reboot test (boot 3).
- ADR-039 TODO closed (E6 limits, caching None). ISS-019, ISS-020 logged. Runbooks and 3 notes drafted.

## Next steps
**Working style** (Samir's feedback, sessions 06–07): model first, then Claude gives the ready commands and explains
what each one does and what the output means. Longer scripts are fine when explained block by block. No "write the
command yourself" exercises; Checks are for concepts only. Permission prompts: answer **"Yes" once, not "always allow"**
(ISS-020).
1. Samir: review the drafts: notes `nat-gateway`, `cloud-init-custom-data`, `data-disks`; runbooks `add-a-vm`,
   `splunk-install-rocky` (section 1).
2. **OS prep on `splk-sa-01`** (docs first: Splunk 10.6 Linux prerequisites, RHEL 9 docs). Decide the two open
   decisions (THP method, `RequiresMountsFor`) as ADRs, then: `splunk` user, `chown -R splunk:splunk /opt/splunk`,
   ulimits, chrony, firewalld. Runbook section 2 while doing it.
3. Splunk 10.6 install (runbook section 3): download + checksum, RPM, `user-seed.conf`, `enable boot-start
   -systemd-managed 1 -user splunk`. `nsg-search` rule for 8000 if needed (ADR-036).
4. Cost: on or after 2026-11-28, read the real charge of the StandardV2 IP and the boot-diagnostics storage in Cost analysis.
5. Clean up `.claude/settings.local.json` (ISS-020): broad `az vm *`, `az network *`, `az resource *`, `az monitor *`,
   `az consumption *`, `git add *`.
6. Any session that starts a VM ends with `scripts/lab-stop.sh` ([runbook](runbooks/lab-start-stop.md)).
7. Later:
   - Notes after the install: Splunk disk layout and `minFreeSpace`
   - Skipped for now (Samir, 2026-11-26): notes `private-dns` and `run-command`; re-check of build log entries 1–2
   - Verify in the docs: private DNS records on deallocate/start; how long Azure waits for the guest vs splunkd's stop
     timeout (ISS-017); that an Azure VM can't be renamed (ADR-036)
   - ISS-002 (optional); Tailscale repo policy vs console; `shellcheck` for the scripts
   - Phase 3: `add-a-vm.md` rollback section when `splk-sa-01` is retired
   - Phase 6: `PermitRootLogin no` baseline; `azurerm` support for StandardV2 NAT (else `azapi`); Samir previews both
     diagrams and the scaffold. Idea (not decided): optional "egress firewall" exercise (ADR-023 option B with logging)

## Blockers
- None.

## Open decisions
| Topic | Needed by | Notes |
|---|---|---|
| How to disable THP (tuned profile vs systemd unit vs kernel argument) | Phase 2 (OS prep) | Splunk 10.6 says turn THP off but gives no method |
| `RequiresMountsFor=/opt/splunk` drop-in for `Splunkd.service` | Phase 2 (OS prep) | ADR-039 TODO |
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
| Compute | $0.121/h per running VM (both: $0.242/h). Session 11: both ran ≈ 1–2.5 h |
| November cost | €13.18 to date (portal, 2026-11-23; not re-checked) |
| Budget | `budget-splunklab-monthly`: **€100/month** (alerts €50/€80/€100 actual, €100 forecast); expires 2028-10-31 |
