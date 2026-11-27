# Splunk OS prep on Rocky 9: THP, limits, mount ordering, service account

> Verified on: Splunk 10.6 / Rocky Linux 9.9 (systemd 252, kernel 5.14.0-741) / Azure, 2026-11-26 · Status: Draft

## What it is
The host settings a Splunk Enterprise node needs before and right after the RPM install: THP off, a `splunk`
service account, process limits, and start/stop ordering of `Splunkd.service` against the `/opt/splunk` data disk.

## Why it matters
- **THP** (Transparent Huge Pages): the kernel hands out 2 MiB pages automatically (fewer TLB misses for big,
  long-lived processes). Costs: compaction stalls (`defrag`), khugepaged CPU, memory bloat. Splunk runs many
  short-lived search processes. Splunk 10.6: *"Either combination of having THP or direct memory compaction turned
  on can severely degrade performance."*
- **Limits:** Splunk 10.6 minimums: open files 64000, user processes 16000, file size unlimited. Under systemd,
  **`/etc/security/limits.conf` doesn't apply** (no PAM session): the unit's `Limit*` lines do.
- **Mount ordering:** `/opt/splunk` is mounted with `nofail`, so nothing orders Splunkd against it unless we say so.
  `RequiresMountsFor=` = start only after the mount, stop splunkd before the unmount.
- **Not root:** running as root is blocked by default since 10.2.

## How
```
# <node>: /etc/tmpfiles.d/lab-thp.conf  (ADR-041; repo: splunk/install/tmpfiles.d/lab-thp.conf)
w /sys/kernel/mm/transparent_hugepage/enabled - - - - never
w /sys/kernel/mm/transparent_hugepage/defrag  - - - - never
```
```bash
# <node>: apply now; at boot systemd-tmpfiles-setup does it, before every normal service
sudo systemd-tmpfiles --create /etc/tmpfiles.d/lab-thp.conf

# <node>: service account (ADR-043), BEFORE the RPM install
sudo useradd --system --user-group --home-dir /opt/splunk --no-create-home \
  --shell /bin/bash --comment "Splunk Enterprise" splunk
```
```ini
# <node>: /etc/systemd/system/Splunkd.service.d/lab-splunkd.conf
# (ADR-040; repo: splunk/install/systemd/Splunkd.service.d/; AFTER `enable boot-start`, then daemon-reload)
[Unit]
RequiresMountsFor=/opt/splunk

[Service]
LimitNPROC=16000
TasksMax=16000
LimitFSIZE=infinity
```
- Splunk 10.6 order: user first, then the RPM. Its postinstall script chowns `/opt/splunk` to `splunk:splunk`, so no
  manual `chown -R` is needed (observed 2026-11-27). Full sequence: runbook `splunk-install-rocky.md` section 3.
- Checked on the running splunkd (2026-11-27, `/proc/<pid>/limits`): open files 65536 (generated unit), processes
  16000 and file size unlimited (drop-in).

## Gotchas
- **9.x course vs here:** the course disables THP with a SysV init script (`/etc/init.d`, Debian `update-rc.d`) and
  raises ulimits the init.d way. Neither fits Rocky 9 with systemd-managed Splunk.
- The kernel argument `transparent_hugepage=never` sets only `enabled`; there is no boot argument for `defrag`.
- A THP change affects only **future** allocations: it must be off before splunkd starts.
- RHEL 9 defaults on an 8 GB node: `DefaultLimitNPROC=30359`, `DefaultTasksMax=48574` (80%, a RHEL change; upstream
  documents 15% ≈ 9100). We pin 16000 anyway, so the file says what Splunk gets (ADR-040).
- Re-running `enable boot-start` rewrites `Splunkd.service`; a drop-in survives. Don't use `systemctl edit --full`.
- Splunk's page shows `groupadd splunk` then a bare `useradd splunk`: on RHEL (`USERGROUPS_ENAB yes`) that clashes.
  Use `--user-group` (or `-g splunk`).

## Verify / troubleshoot
```bash
# <node>
cat /sys/kernel/mm/transparent_hugepage/{enabled,defrag}     # [never] / [never]
systemctl show -p DefaultTasksMax -p DefaultLimitNPROC       # the distro's defaults
id splunk; sudo passwd -S splunk                             # system uid/gid; LK (locked)
# after the install
systemctl cat Splunkd                                        # unit + drop-in
systemctl show Splunkd -p RequiresMountsFor -p LimitNPROC -p TasksMax -p LimitNOFILE -p LimitFSIZE
```
- Logs (after the install): splunkd writes its ulimits to `$SPLUNK_HOME/var/log/splunk/splunkd.log` at every start.

## Official docs
- Splunk 10.6, THP known issue: <https://help.splunk.com/en/splunk-enterprise/release-notes-and-updates/release-notes/10.6/known-issues-for-this-release/transparent-huge-memory-pages-and-splunk-performance>
- Splunk 10.6, run as a systemd service: <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service>
- Splunk 10.6, system requirements (ulimits): <https://help.splunk.com/en/splunk-enterprise/get-started/install-and-upgrade/10.6/plan-your-splunk-enterprise-installation/system-requirements-for-use-of-splunk-enterprise-on-premises>
- Splunk 10.6, run as a non-root user: <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/run-splunk-enterprise-as-a-different-or-non-root-user>
- tmpfiles.d(5), systemd 252: <https://www.freedesktop.org/software/systemd/man/252/tmpfiles.d.html>
- systemd.unit(5), systemd 252: <https://www.freedesktop.org/software/systemd/man/252/systemd.unit.html>
- Kernel, transparent hugepages: <https://docs.kernel.org/admin-guide/mm/transhuge.html>

## Related
- ADR-039, ADR-040, ADR-041, ADR-043 · runbook [`splunk-install-rocky.md`](../../docs/runbooks/splunk-install-rocky.md)
  section 2 · [`firewalld.md`](firewalld.md) · [`../azure/time-sync-chrony.md`](../azure/time-sync-chrony.md)
- SPLK-1003: no blueprint section of its own; the course covers it in its install section (THP, ulimits, boot-start).
