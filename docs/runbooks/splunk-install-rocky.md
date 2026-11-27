# Runbook: install Splunk Enterprise 10.6 on Rocky Linux 9

> Last run: sections 1–2 on `splk-sa-01`, 2026-11-26 (sessions 11–12); sections 3–4 on `splk-sa-01` with Splunk
> 10.6.2.5, 2026-11-27 (session 13). Draft: Samir to review.

## Purpose
- Prepare a lab VM built with [`add-a-vm.md`](add-a-vm.md) and install Splunk Enterprise 10.6 under `/opt/splunk`,
  the same way on every node.

## Prerequisites
- The VM passed `add-a-vm.md` (static IP, mask verified on boot 2, outbound through the NAT gateway).
- A data disk on LUN 0, empty (ADR-039: Standard SSD, host caching None).
- `gw-01` running; `ssh <vm-name>` works.

## 1. Data disk at /opt/splunk (ADR-039)
Docs: Microsoft, attach a data disk (partition, mkfs, fstab by UUID, `nofail`):
<https://learn.microsoft.com/en-us/azure/virtual-machines/linux/attach-disk-portal>; NVMe device names on v6 sizes:
<https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-linux> (both checked 2026-11-26).

```
Azure LUN 0 --> /dev/nvme0n2  (stable alias: /dev/disk/azure/data/by-lun/0; Azure adds NO "0-part1" link)
                  `- GPT --> nvme0n2p1 (whole disk) --> XFS, label "splunk", UUID --> mounted at /opt/splunk
```

**1.1 Pre-checks (read-only).** Confirm which device is LUN 0 **before** writing anything to it.
```bash
# <vm-name>: data disk pre-checks (read-only)
ls -l /dev/disk/azure/data/by-lun/                          # 0 -> ../../../../nvme0n2
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n2     # the planned size, no partitions, no filesystem
rpm -q parted xfsprogs                                      # both installed on the RESF image (parted 3.5, xfsprogs 6.4)
cat /etc/fstab                                              # image style: XFS "defaults 0 1" for /, "0 0" for /boot
ls -ld /opt/splunk                                          # must not exist yet
```

**1.2 Partition, format, mount.** Run once. ⚠️ Re-running `mklabel` writes a new, empty partition table: harmless before
`mkfs`, destroys the filesystem after.
```bash
# <vm-name>: GPT + one partition over the whole disk, addressed by its stable Azure name
sudo parted /dev/disk/azure/data/by-lun/0 --script mklabel gpt mkpart splunk xfs 0% 100%
sudo partprobe /dev/nvme0n2
lsblk -o NAME,SIZE,TYPE /dev/nvme0n2                 # nvme0n2p1, slightly smaller than the disk (GPT + alignment)

# <vm-name>: XFS filesystem (RHEL default; supported by Splunk 10.6)
sudo mkfs.xfs -L splunk /dev/nvme0n2p1

# <vm-name>: fstab by UUID with nofail, backed up first, then tested by mounting FROM fstab
sudo cp -a /etc/fstab /etc/fstab.bak-$(date +%F)
sudo mkdir /opt/splunk
UUID=$(sudo blkid -s UUID -o value /dev/nvme0n2p1); echo "UUID=$UUID"
echo "UUID=$UUID /opt/splunk xfs defaults,nofail 0 0" | sudo tee -a /etc/fstab
sudo findmnt --verify                                # "Success, no errors or warnings detected"
sudo systemctl daemon-reload                         # fstab becomes opt-splunk.mount; reload after editing
sudo mount -a

# <vm-name>: SELinux label of the new filesystem root
sudo restorecon -Rv /opt/splunk                      # unlabeled_t -> usr_t
```
Why these choices:
- `defaults,nofail 0 0`: `nofail` lets the VM boot without the disk (then `/opt/splunk` is an empty directory and
  splunkd fails to start, which beats writing indexes onto the OS disk). `0 0` mirrors the image's `/boot` line;
  `fsck.xfs` does nothing at boot anyway. Microsoft's example ends in `1 2`.
- `mount -a`, not a hand-typed mount: it proves the fstab line itself.

**1.3 Verify, then reboot once.**
```bash
# <vm-name>: verify the mount
ls -Zd /opt/splunk                   # system_u:object_r:usr_t:s0
findmnt /opt/splunk                  # /dev/nvme0n2p1 xfs rw,relatime,seclabel,...
df -h /opt/splunk                    # ~ disk size; ~0.5 GB "used" on an empty 64 GB XFS is metadata and log
sudo reboot
```
After the reboot:
```bash
# <vm-name>: mounted by systemd at boot? mask still holding?
findmnt /opt/splunk                                          # /dev/nvme0n2p1 xfs
systemctl is-active opt-splunk.mount                         # active
ls -Zd /opt/splunk                                           # usr_t (labels are stored on disk)
sudo blkid /dev/nvme0n2p1                                    # LABEL="splunk" TYPE="xfs" PARTLABEL="splunk"
udevadm info /sys/class/net/eth1 | grep NM_UNMANAGED         # E: NM_UNMANAGED=1
```
`splk-sa-01` result (2026-11-26): all as expected. fstab line `UUID=<fs-uuid> /opt/splunk xfs defaults,nofail 0 0`.

**Rollback** (before Splunk is installed): `sudo umount /opt/splunk`, remove the line from `/etc/fstab` (or restore the
backup), `sudo systemctl daemon-reload`. The disk itself is removed in Azure (needs Samir's OK).

## 2. OS prep (ADR-041 to ADR-044)
Docs: cited in each ADR. The ulimits and the `/opt/splunk` mount dependency are **not** set here: they go into a
`Splunkd.service` drop-in after the install (ADR-040, section 3), because limits.conf doesn't apply to a systemd
service. Order matters only in 2.5 (check the zone before starting firewalld).

**2.1 Snapshot (read-only).** What the image ships, before changing anything.
```bash
# <vm-name>: OS prep snapshot (read-only)
cat /sys/kernel/mm/transparent_hugepage/{enabled,defrag}     # RESF image: [always] / [madvise]
rpm -q tuned chrony firewalld                                 # RESF image: tuned and firewalld NOT installed
chronyc sources; grep -Ev '^\s*(#|$)' /etc/chrony.conf        # #* PHC0; "refclock PHC /dev/ptp_hyperv ..." already there
cat /sys/class/ptp/*/clock_name                               # hyperv
systemctl show -p DefaultTasksMax -p DefaultLimitNPROC        # 8 GB node: 48574 / 30359 (ADR-040)
```

**2.2 THP off (ADR-041).** Repo copy: [`lab-thp.conf`](../../splunk/install/tmpfiles.d/lab-thp.conf).
```bash
# <vm-name>: create the tmpfiles file, apply it now, check
sudo tee /etc/tmpfiles.d/lab-thp.conf >/dev/null <<'EOF'
# ADR-041: THP and direct compaction off at every boot (repo: splunk/install/tmpfiles.d/lab-thp.conf)
# Type Path                                         Mode User Group Age Argument
w      /sys/kernel/mm/transparent_hugepage/enabled  -    -    -     -   never
w      /sys/kernel/mm/transparent_hugepage/defrag   -    -    -     -   never
EOF
ls -lZ /etc/tmpfiles.d/lab-thp.conf                           # root root -rw-r--r-- ... etc_t
sudo systemd-tmpfiles --create /etc/tmpfiles.d/lab-thp.conf
cat /sys/kernel/mm/transparent_hugepage/{enabled,defrag}     # [never] in both
```
- `sudo tee`, not `sudo cat > file`: a redirect runs in your own (non-root) shell.
- Only future allocations change, so THP must be off before splunkd starts; boot order guarantees it.

**2.3 Time sync (ADR-042).** The image already syncs to the Azure host clock; one line changes.
```bash
# <vm-name>: makestep 1.0 3 -> 1.0 -1 (Microsoft's Azure guidance), with a dated backup
sudo cp -a /etc/chrony.conf /etc/chrony.conf.bak-$(date +%F)
sudo sed -i 's/^makestep 1\.0 3$/makestep 1.0 -1/' /etc/chrony.conf
diff /etc/chrony.conf.bak-$(date +%F) /etc/chrony.conf        # only: < makestep 1.0 3   > makestep 1.0 -1
sudo systemctl restart chronyd
chronyc sources; chronyc tracking                             # #* PHC0, Leap status: Normal
```
- Right after the restart an internet server may be selected first (`#? PHC0`, `Reach 3`: too few samples). PHC0
  takes over within a minute or two.

**2.4 `splunk` service account (ADR-043).**
```bash
# <vm-name>: check, create, verify
grep -E '^(USERGROUPS_ENAB|SYS_UID_MIN|SYS_UID_MAX)' /etc/login.defs   # yes / 201 / 999
getent passwd splunk; getent group splunk                              # no output
sudo useradd --system --user-group --home-dir /opt/splunk --no-create-home \
  --shell /bin/bash --comment "Splunk Enterprise" splunk
id splunk; getent passwd splunk; sudo passwd -S splunk                 # system uid/gid; /opt/splunk:/bin/bash; LK
```
- `/opt/splunk` stays owned by root until the RPM install: its postinstall script chowns it to `splunk:splunk`
  (section 3.2).

**2.5 firewalld (ADR-044).** Check the zone **before** starting it (no lockout).
```bash
# <vm-name>: install, check offline, start, trim to ssh
sudo dnf install -y firewalld
sudo firewall-offline-cmd --list-all                          # "services:" must include ssh
sudo systemctl enable --now firewalld
sudo firewall-cmd --get-active-zones                          # public, interfaces: eth0
sudo firewall-cmd --permanent --zone=public --remove-service=cockpit --remove-service=dhcpv6-client
sudo firewall-cmd --reload
sudo firewall-cmd --list-services                             # ssh
```
- From the laptop: the VM agent is still `Ready`
  (`az vm get-instance-view -g <rg> -n <vm-name> --subscription "Samir" --query "instanceView.vmAgent.statuses[0].displayStatus"`).
- Splunk ports are opened per role later, in firewalld **and** the NSG ([network.md](../architecture/network.md)).

**2.6 Reboot test.**
```bash
# <vm-name>: after `sudo reboot` (read-only)
uptime -s; findmnt /opt/splunk                                       # just now; /dev/nvme0n2p1 xfs
cat /sys/kernel/mm/transparent_hugepage/{enabled,defrag}            # [never] / [never]
grep '^makestep' /etc/chrony.conf; chronyc sources                  # makestep 1.0 -1; #* PHC0
systemctl is-enabled firewalld; sudo firewall-cmd --list-services   # enabled; ssh
id splunk
udevadm info /sys/class/net/eth1 | grep NM_UNMANAGED; ip -br addr   # NM_UNMANAGED=1; eth1 without IPv4
```
`splk-sa-01` result (2026-11-26, boot 4): all as expected. `eth0` also shows an `fe80::` IPv6 link-local address: the
kernel creates it on every interface; it doesn't mean the VNet has IPv6.

## 3. Install Splunk Enterprise 10.6
Docs (10.6, checked 2026-11-27):
[Install on Linux](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/install-splunk-enterprise-on-linux-or-macos/install-on-linux),
[Install securely](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/secure-your-splunk-enterprise-installation/install-splunk-enterprise-securely)
(checksum, GPG),
[Create secure administrator credentials](https://help.splunk.com/en/splunk-enterprise/administer/manage-users-and-security/10.6/install-splunk-enterprise-securely/create-secure-administrator-credentials),
[user-seed.conf](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/configuration-file-reference/10.6.1-configuration-file-reference/user-seed.conf),
[Start for the first time](https://help.splunk.com/en/splunk-enterprise/administer/install-and-upgrade/10.6/start-using-splunk-enterprise/start-splunk-enterprise-for-the-first-time),
[Run as a systemd service](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/start-splunk-enterprise-and-perform-initial-tasks/run-splunk-enterprise-as-a-systemd-service).

Order: download → verify → read the RPM scripts → install → seed the admin → **first start by hand** → stop →
boot-start + drop-in → start under systemd → port 8000. The first start is done by hand because that's where Splunk
takes the license and reads `user-seed.conf`; under systemd nothing could answer a prompt.

**3.1 Download and verify.** As the admin user, in a working folder on the OS disk (`/opt/splunk` is the install
target). The download link and its `.sha512` come from the splunk.com download page (login needed).
```bash
# <vm-name>: download (RPM ~1.8 GB for 10.6.2.5) and check hash + signature
df -h / /opt/splunk
mkdir -p ~/splunk-install && cd ~/splunk-install
RPM=splunk-<version>-<build>.x86_64.rpm
BASE=https://download.splunk.com/products/splunk/releases/<version>/linux
curl -fLO "$BASE/$RPM"; curl -fLO "$BASE/$RPM.sha512"
echo "$(cut -d' ' -f2 "$RPM.sha512")  $RPM" | sha512sum -c -    # <rpm>: OK
curl -fLO https://docs.splunk.com/images/6/6b/SplunkPGPKey.pub
gpg --show-keys SplunkPGPKey.pub      # rsa4096 2018-07-27, 58C3 3310 B7A3 54C1 279D B669 5EFA 01ED B3CD 4420, no expiry
rpm -Kv "$RPM"                        # digests OK; signatures "key ID b3cd4420: NOKEY"
sudo rpm --import SplunkPGPKey.pub    # adds gpg-pubkey-b3cd4420-5b5b79b1 (undo: sudo rpm -e gpg-pubkey-b3cd4420)
rpm -Kv "$RPM"                        # signatures "V4 RSA/SHA256 Signature, key ID b3cd4420: OK"
```
- Splunk's `.sha512` is in OpenSSL format (`SHA512(<file>)= <hash>`), which `sha512sum -c` can't read; the `echo`
  rebuilds the `<hash>  <file>` line.
- The hash proves the file matches the hash published on the same site; the signature proves Splunk's key signed it
  (the key comes from `docs.splunk.com`, the RPM from `download.splunk.com`). SHA-256 signatures pass RHEL 9's crypto
  policy.

**3.2 Read the RPM's install scripts (read-only).** They run as root; the install docs don't describe them.
```bash
# <vm-name>: what the RPM will run
rpm -qp --scripts "$RPM" > rpm-scripts.txt; wc -l rpm-scripts.txt     # 853 lines (10.6.2.5)
grep -nE 'scriptlet|useradd|groupadd|usermod|chown|systemctl' rpm-scripts.txt
sed -n '380,500p;585,620p' rpm-scripts.txt                              # line numbers for 10.6.2.5
```
What the 10.6.2.5 scripts do (Linux, Enterprise branch):
- preinstall: `groupadd splunk` only if `getent group splunk` fails; `useradd … -d $SPLUNK_HOME -s /bin/bash -g splunk
  splunk` only if `id splunk` fails. **The ADR-043 account from 2.4 is reused unchanged.** Without it, `useradd` (no
  `-r`) would create a regular account (uid ≥ 1000).
- preinstall also stops a running Splunk unit and runs an upgrade check, both only on an existing install.
- postinstall: `find "$SPLUNK_HOME" ! -user splunk -exec chown splunk:splunk {} \;` when the user exists, the mount
  point included. **No manual `chown -R`.**
- A `%pre` script that exits non-zero aborts the install.

**3.3 Install.**
```bash
# <vm-name>: install (1-2 minutes), then check
sudo rpm -ivh "$RPM"                    # "no need to run the splunk-preinstall upgrade check" ... "complete"
rpm -qi splunk | head -n 12             # Version 10.6.2.5, Signature RSA/SHA256 ... Key ID 5efa01edb3cd4420
cat /opt/splunk/etc/splunk.version      # VERSION=10.6.2.5, BUILD=<build>
sudo find /opt/splunk \( ! -user splunk -o ! -group splunk \) -print | head     # no output
df -h /opt/splunk                       # ~5.3 GB used (4.99 GB installed + XFS metadata)
```
- Harmless: `find: '/opt/splunk/lib/python3.7/site-packages': No such file or directory`. A leftover postinstall line;
  10.6 ships Python 3.13. The script still ends with `complete`.
- `rpm -qp --qf '%{SIZE}'` prints `(none)`: packages over 4 GiB store their size in `%{LONGSIZE}`.
- Splunk isn't started and has no systemd unit yet.

**3.4 Admin account via `user-seed.conf`** (before the first start; never committed). The plaintext password must not
land in shell history, the sudo log, a file or a chat.
```bash
# <vm-name>: a shell as splunk (sudo logs only this, never the password)
sudo -iu splunk
# as splunk:
unset HISTFILE
read -rsp 'New Splunk admin password: ' PW; echo
HASH=$(/opt/splunk/bin/splunk hash-passwd "$PW"); unset PW
[[ $HASH == '$6$'* ]] && echo "hash OK (${#HASH} chars)" || echo "unexpected output, stop"   # 106 chars: SHA-512 crypt
umask 077
mkdir -p /opt/splunk/etc/system/local
printf '%s\n' '[user_info]' 'USERNAME = admin' "HASHED_PASSWORD = $HASH" > /opt/splunk/etc/system/local/user-seed.conf
unset HASH
ls -l /opt/splunk/etc/system/local/user-seed.conf          # -rw------- splunk splunk
sed -E 's/^(HASHED_PASSWORD) = .*/\1 = <redacted>/' /opt/splunk/etc/system/local/user-seed.conf
exit
```
- `printf '%s\n'` prints each argument on its own line. The `$` signs inside the hash are part of the variable's
  value, so the shell doesn't expand them again. (Session 13 used an equivalent `printf` with a `%s` in the format
  string; this form also passes the repo's leak check.)
- `etc/system/local` is unavoidable here: a one-time bootstrap file. Splunk ignores it once `etc/passwd` exists, and
  **deletes it after the first start** (observed; the docs don't say).
- `hash-passwd` works before the first start, without a license prompt.

**3.5 First start by hand, as `splunk`.**
```bash
# <vm-name>: first start (accepts the license terms in /opt/splunk/license-eula.txt)
sudo -iu splunk /opt/splunk/bin/splunk start --accept-license --answer-yes --no-prompt
```
Expected (10.6.2.5): "This appears to be your first time running this version"; port checks 8000, 8089,
127.0.0.1:8065, 8191; new certificates in `etc/auth` (`CN=<vm-name>, O=SplunkUser`); "Validating installed files
against hashes … All installed files intact"; "Waiting for web server at http://127.0.0.1:8000 … Done".
```bash
# <vm-name>: after the first start (read-only)
ls -l /opt/splunk/ftr /opt/splunk/etc/system/local/user-seed.conf /opt/splunk/etc/passwd 2>&1   # only passwd (600)
sudo find /opt/splunk \( ! -user splunk -o ! -group splunk \) -print | head                        # no output
sudo ss -tlnp
curl -sI http://127.0.0.1:8000 | head -1                                                           # 303 See Other
```
What a 10.6.2.5 standalone listens on (`ss -tlnp`, 2026-11-27):

| Address | Port | Process |
|---|---|---|
| 0.0.0.0 | 8000, 8089 | splunkd (Web, management) |
| 0.0.0.0 | **5432** | postgres (10.x storage sidecar): on all interfaces, blocked by firewalld and the NSG |
| 127.0.0.1 | 8065 | python3.13 (appserver) |
| 127.0.0.1 | 6432 / 5433, 5434 / 5435 / 8194 | pgbouncer / traefik / splunk-postgres / ipc_broker |
| 127.0.0.1 | ~20 random ports | sidecars: supervisor, opamp, identity, metadata, topology, spotlight, spl2, agent manager, cmp-orch, kvstore-pdl |
| none | 8191 | nothing: the KV store runs as `kvstore-pdl` on localhost (3.8) |
| 0.0.0.0 | 22, 111 | sshd; rpcbind (Rocky image, socket-activated; not Splunk) |

**3.6 systemd: boot-start and the ADR-040 drop-in.**
```bash
# <vm-name>: stop the hand-started instance, generate the unit as root
sudo -iu splunk /opt/splunk/bin/splunk stop
sudo /opt/splunk/bin/splunk enable boot-start -systemd-managed 1 -user splunk -group splunk    # no prompts
systemctl cat Splunkd
```
The generated unit (10.6.2.5) has `Type=simple`, `Restart=always`, `ExecStart=… _internal_launch_under_systemd`,
`KillMode=mixed`, `KillSignal=SIGINT`, `TimeoutStopSec=360`, `LimitNOFILE=65536`, `User=`/`Group=splunk`,
`Delegate=true`, `MemoryMax=<total RAM in bytes>`, `After=`/`Wants=network-online.target`, and an `ExecStartPost` that
chowns its cgroup. Splunk: "Do not change these values without appropriate guidance". The drop-in only adds what's
missing.
```bash
# <vm-name>: the drop-in = repo file splunk/install/systemd/Splunkd.service.d/lab-splunkd.conf
sudo mkdir -p /etc/systemd/system/Splunkd.service.d
sudo tee /etc/systemd/system/Splunkd.service.d/lab-splunkd.conf >/dev/null <<'EOF'
<paste the repo file here>
EOF
ls -lZ /etc/systemd/system/Splunkd.service.d/lab-splunkd.conf     # root root -rw-r--r-- systemd_unit_file_t
sudo systemctl daemon-reload
systemctl show Splunkd -p User -p Requires -p RequiresMountsFor -p LimitNOFILE -p LimitNPROC -p TasksMax \
  -p LimitFSIZE -p MemoryMax -p TimeoutStopUSec -p Restart
#   Requires=... opt-splunk.mount ...; LimitNOFILE=65536; LimitNPROC=16000; TasksMax=16000; LimitFSIZE=infinity
systemctl is-enabled Splunkd                                                       # enabled
sudo find /opt/splunk \( ! -user splunk -o ! -group splunk \) -print | head        # no output (the CLI ran as root)

# <vm-name>: start under systemd, check the limits on the real process
sudo systemctl start Splunkd
systemctl status Splunkd --no-pager | head -15            # active (running); Drop-In: lab-splunkd.conf
grep -E 'Max (open files|processes|file size)' /proc/$(systemctl show -p MainPID --value Splunkd)/limits
#   Max file size unlimited; Max processes 16000; Max open files 65536
```
- From now on: `sudo systemctl start|stop|restart Splunkd` only (docs: unprivileged users must use sudo).
- First minute on a D2s_v6: about 2.6 GB RAM and 290 tasks, the sidecars included.

**3.7 Port 8000: NSG and firewalld** (ADR-045; HTTP for now, ADR-046). Both layers must allow it.
- NSG: `nsg-search` › Inbound › `Allow-SplunkWeb-From-Gw`: source `10.10.5.10`, destination the own subnet CIDR, TCP
  8000, Allow, priority 120 (build log entry 11).
- firewalld: the repo's [`splunk-web.xml`](../../splunk/install/firewalld/splunk-web.xml) as a service.
```bash
# <vm-name>: copy the repo file, VALIDATE, load, add to the zone, apply
sudo tee /etc/firewalld/services/splunk-web.xml >/dev/null <<'EOF'
<paste the repo file here>
EOF
sudo firewall-cmd --check-config && echo "config OK"      # stop on any error (ISS-022)
sudo firewall-cmd --reload                                 # firewalld doesn't watch the directory
sudo firewall-cmd --info-service=splunk-web                # ports: 8000/tcp
sudo firewall-cmd --permanent --zone=public --add-service=splunk-web
sudo firewall-cmd --reload
sudo firewall-cmd --zone=public --list-services          # splunk-web ssh
```
- `/etc/firewalld/services/` is root-only: `ls` needs `sudo`.
- Which layer blocks? From the laptop a firewalld REJECT looks like a timeout (the ICMP reject doesn't come back
  through `gw-01`). Ask the host instead: `sudo firewall-cmd --set-log-denied=unicast`, then
  `sudo journalctl -kf | grep --line-buffered -E 'REJECT|DROP'`: a `filter_IN_public_REJECT: … DPT=8000` line means
  firewalld; no line means the NSG. Afterwards `sudo firewall-cmd --set-log-denied=off`.

**3.8 KV store status (read-only).**
```bash
# <vm-name>: the CLI prompts for the admin user and password (nothing in history)
sudo -iu splunk /opt/splunk/bin/splunk show kvstore-status
```
10.6.2.5: `status : ready`, `standalone : 1`; `port : 8191` and `storageEngine : wiredTiger` come with `warnMsg : fields
port & storageEngine are deprecated`; "Cohosted KVStore Information": `type : Pdl`, `service :
https://127.0.0.1:<random port>/`. The output includes the instance `guid`: redact it before pasting into docs. The
CLI also warns that server hostname validation is off (`cliVerifyServerName`, ADR-046 TODO).

## 4. Verify
```bash
# <vm-name>: service and firewall (read-only)
systemctl is-enabled Splunkd; systemctl is-active Splunkd    # enabled; active
sudo firewall-cmd --zone=public --list-services              # splunk-web ssh
```
From the laptop: `http://<vm-name>.splunklab.internal:8000` shows the login page; log in as `admin`.

`splk-sa-01` result (2026-11-27, Splunk 10.6.2.5): all as expected; Splunk Web reached by FQDN through Tailscale.
TODO (phase 2): reboot test with Splunk installed (starts at boot, after `opt-splunk.mount`); `splunk version`;
`btool --debug`.

## Related
- ADRs: ADR-036, ADR-038, ADR-039, ADR-040, ADR-041, ADR-042, ADR-043, ADR-044, ADR-045, ADR-046 · Issues: ISS-016,
  ISS-019, ISS-022 · Build log: entries 10, 11
