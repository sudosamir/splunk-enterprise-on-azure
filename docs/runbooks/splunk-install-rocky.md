# Runbook: install Splunk Enterprise 10.6 on Rocky Linux 9

> Last run: section 1 on `splk-sa-01`, 2026-11-26 (session 11). Sections 2–4: TODO (phase 2). Draft: Samir to review.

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

## 2. OS prep
TODO (phase 2): `splunk` user and group (Splunk 10.2+ doesn't create it), then `chown -R splunk:splunk /opt/splunk`;
THP off (open decision: tuned profile vs systemd unit vs kernel argument); ulimits (64000 open files, 16000 processes);
chrony; firewalld rules; `RequiresMountsFor=/opt/splunk` drop-in for `Splunkd.service` (open decision, ADR-039).

## 3. Install Splunk Enterprise 10.6
TODO (phase 2): download and checksum, RPM install to `/opt/splunk`, first start, admin user via `user-seed.conf`
(never committed), `enable boot-start -systemd-managed 1 -user splunk`.

## 4. Verify
TODO (phase 2): `systemctl status Splunkd`, `splunk version`, `btool --debug`, Splunk Web through the tailnet.

## Related
- ADRs: ADR-036, ADR-038, ADR-039 · Issues: ISS-016, ISS-019 · Build log: entry 10
