# Runbook: install Splunk Enterprise 10.6 on Rocky Linux 9

> Last run: sections 1–2 on `splk-sa-01`, 2026-11-26 (sessions 11–12). Sections 3–4: TODO (phase 2). Draft: Samir to
> review.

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
- `/opt/splunk` stays owned by root until after the RPM install (section 3: `chown -R`, Splunk's order).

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
TODO (phase 2): download and checksum, RPM install to `/opt/splunk`, first start, admin user via `user-seed.conf`
(never committed), `enable boot-start -systemd-managed 1 -user splunk`. Then the ADR-040 drop-in
[`lab-splunkd.conf`](../../splunk/install/systemd/Splunkd.service.d/lab-splunkd.conf) to
`/etc/systemd/system/Splunkd.service.d/` (`RequiresMountsFor=/opt/splunk`, `LimitNPROC`/`TasksMax` 16000,
`LimitFSIZE=infinity`), `systemctl daemon-reload`, and check with `systemctl cat Splunkd`. Then `chown -R
splunk:splunk /opt/splunk` before the first start (ADR-043; first check `rpm -qp --scripts <rpm>`), and port 8000 in
firewalld (ADR-044) and the `nsg-search` rule (ADR-036).

## 4. Verify
TODO (phase 2): `systemctl status Splunkd`, `splunk version`, `btool --debug`, Splunk Web through the tailnet.

## Related
- ADRs: ADR-036, ADR-038, ADR-039, ADR-040, ADR-041, ADR-042, ADR-043, ADR-044 · Issues: ISS-016, ISS-019 · Build
  log: entry 10
