# Splunk 10.6 install on Rocky 9: RPM, admin seed, first start, systemd

> Verified on: Splunk 10.6.2.5 / Rocky Linux 9.9 / Azure, 2026-11-27 · Status: Draft

## What it is
The install sequence for a Splunk Enterprise node: verified RPM → hashed admin seed → first start by hand → stop →
systemd-managed service. Full commands with expected outputs: runbook
[`splunk-install-rocky.md`](../../docs/runbooks/splunk-install-rocky.md) section 3.

## Why it matters
- The **first start** accepts the license and reads `user-seed.conf`. Once `etc/passwd` exists, the seed is ignored.
- The RPM's own scripts run as root, create the `splunk` user if missing and chown `$SPLUNK_HOME`. The install docs
  don't say so: read them first (`rpm -qp --scripts`).
- Under systemd the **unit** sets the limits, not your login session. Start/stop only with `sudo systemctl`.

## How
```bash
# <node>, as the admin user: verify (hash = integrity, GPG = who signed it), read the scripts, install
echo "$(cut -d' ' -f2 "$RPM.sha512")  $RPM" | sha512sum -c -      # Splunk's .sha512 is OpenSSL format
sudo rpm --import SplunkPGPKey.pub && rpm -Kv "$RPM"            # signatures: key ID b3cd4420: OK
rpm -qp --scripts "$RPM" | less                                 # what runs as root at install
sudo rpm -ivh "$RPM"
```
```ini
# /opt/splunk/etc/system/local/user-seed.conf   (splunk:splunk 0600, written BEFORE the first start; never committed)
[user_info]
USERNAME = admin
HASHED_PASSWORD = <output of splunk hash-passwd, run as splunk>
```
```bash
# <node>: first start by hand (as splunk), then hand over to systemd
sudo -iu splunk /opt/splunk/bin/splunk start --accept-license --answer-yes --no-prompt
sudo -iu splunk /opt/splunk/bin/splunk stop
sudo /opt/splunk/bin/splunk enable boot-start -systemd-managed 1 -user splunk -group splunk
# + ADR-040 drop-in (Splunkd.service.d/lab-splunkd.conf), then:
sudo systemctl daemon-reload && sudo systemctl start Splunkd
```

## Gotchas
- **9.x course vs 10.6:**
  - KV store: no `mongod`, nothing on 8191. `splunk show kvstore-status`: `type : Pdl` on a random localhost port;
    `port` and `storageEngine` are "deprecated" fields.
  - New sidecar processes: supervisor, postgres, pgbouncer, traefik, ipc_broker, and more. **postgres listens on
    `0.0.0.0:5432`**: only firewalld and the NSG keep it closed.
  - Python 3.13 for the appserver; about 5 GB installed; about 2.6 GB RAM a minute after start (8 GB VM).
- RPM preinstall **reuses** an existing `splunk` user/group (`id` / `getent` checks). Without one, its `useradd` (no
  `-r`) makes a regular account with uid ≥ 1000.
- RPM postinstall chowns `$SPLUNK_HOME` to `splunk:splunk`, the mount point included: no manual `chown -R`.
- Never pass the password as an argument through `sudo`: sudo logs the whole command line. Hash it inside a
  `sudo -iu splunk` shell, read with `read -rs`.
- `etc/system/local` is right only for this one-time bootstrap file. Splunk **deletes** `user-seed.conf` after use.
- Splunk Web is plain HTTP by default (`enableSplunkWebSSL = false`): ADR-046.
- Generated unit: `Restart=always`, `KillSignal=SIGINT`, `TimeoutStopSec=360` (6 min), `LimitNOFILE=65536`,
  `MemoryMax` = all RAM. Don't edit it: `enable boot-start` rewrites it. Add a drop-in.
- `rpm -qp --qf '%{SIZE}'` prints `(none)` for packages over 4 GiB: use `%{LONGSIZE}`.

## Verify / troubleshoot
```bash
# <node>
systemctl status Splunkd --no-pager                     # active (running); Drop-In: lab-splunkd.conf
grep -E 'Max (open files|processes|file size)' /proc/$(systemctl show -p MainPID --value Splunkd)/limits
sudo ss -tlnp                                           # what really listens, and on which interface
sudo find /opt/splunk \( ! -user splunk -o ! -group splunk \) -print | head     # no output
sudo -iu splunk /opt/splunk/bin/splunk show kvstore-status                       # prompts for credentials
curl -sI http://127.0.0.1:8000 | head -1                # HTTP/1.1 303 See Other
```
- Logs: `$SPLUNK_HOME/var/log/splunk/splunkd.log`. The health icon in Splunk Web's top bar shows
  `/health/splunkd/details`.

## Official docs
- Install on Linux (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/install-on-linux>
- Install securely (checksum, GPG): <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/secure-your-splunk-enterprise-installation/install-splunk-enterprise-securely>
- Create secure administrator credentials: <https://help.splunk.com/en/splunk-enterprise/administer/manage-users-and-security/10.6/install-splunk-enterprise-securely/create-secure-administrator-credentials>
- user-seed.conf (10.6.1): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/user-seed.conf>
- Start Splunk for the first time: <https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/start-using-splunk-enterprise/start-splunk-enterprise-for-the-first-time>
- Run as a systemd service: <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service>
- web.conf (10.6.1): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/web.conf>
- Components and the network (ports, sidecar): <https://help.splunk.com/en/splunk-enterprise/administer/inherit-a-splunk-deployment/10.6/inherited-deployment-tasks/components-and-their-relationship-with-the-network>

## Related
- [`../linux/splunk-os-prep.md`](../linux/splunk-os-prep.md), [`../linux/firewalld.md`](../linux/firewalld.md) ·
  ADR-040, ADR-043, ADR-045, ADR-046 · ISS-022 · SPLK-1003 blueprint section 1 (Splunk Admin Basics)
