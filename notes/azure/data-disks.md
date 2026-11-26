# Data disks on Azure Linux VMs (Standard SSD, caching, mount)

> Verified on: Azure D2s_v6, Rocky Linux 9.9, 2026-11-26 · Status: Draft

## What it is
A managed disk attached to a VM at a **LUN**. On v6 (NVMe) sizes LUN 0 appears as `/dev/nvme0n2` (the OS disk is
`nvme0n1`). Azure also creates a stable alias `/dev/disk/azure/data/by-lun/<lun>`. Inside the guest it's a raw block
device: partition, filesystem, mount: the RHCSA steps.

## Why it matters
- Splunk wants index storage off the OS volume (ADR-039). Our layout: one data disk at `/opt/splunk`.
- The disk, not the VM, is the performance limit on small Standard SSDs.

## Limits (2026-11-26)
| | IOPS | MB/s | Notes |
|---|---|---|---|
| E6 Standard SSD (64 GiB) | 500 | 100 | credit burst to 600 / 150 for up to 30 min, free, on by default |
| D2s_v6 VM (uncached) | 3,750 | 106 | shared by OS + data disks; 8 data disks max; **no temp disk** |

## Host caching
- **None** for write-heavy disks (Splunk indexes: ours), ReadOnly for read-heavy, ReadWrite only if the app handles
  writing cached data to disk itself.
- Changing it later **detaches and reattaches** the data disk (no VM restart): stop the app and unmount first.

## How
Portal (VM › Disks › Create and attach a new disk), traps marked ⚠️:
- ⚠️ Storage type defaults to **Premium**: choose Standard SSD (policy).
- ⚠️ **Delete disk with VM** is unticked by default.
- ⚠️ Host caching defaults to **Read/Write**: set None.
```bash
# guest: pre-check which device is LUN 0 BEFORE writing anything
ls -l /dev/disk/azure/data/by-lun/                  # 0 -> ../../../../nvme0n2 (Azure adds no "0-part1")
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n2

# guest: GPT + one partition, XFS, fstab by UUID with nofail, mount FROM fstab, SELinux label
sudo parted /dev/disk/azure/data/by-lun/0 --script mklabel gpt mkpart splunk xfs 0% 100%
sudo partprobe /dev/nvme0n2
sudo mkfs.xfs -L splunk /dev/nvme0n2p1
sudo cp -a /etc/fstab /etc/fstab.bak-$(date +%F) && sudo mkdir /opt/splunk
UUID=$(sudo blkid -s UUID -o value /dev/nvme0n2p1)
echo "UUID=$UUID /opt/splunk xfs defaults,nofail 0 0" | sudo tee -a /etc/fstab
sudo findmnt --verify && sudo systemctl daemon-reload && sudo mount -a
sudo restorecon -Rv /opt/splunk                      # unlabeled_t -> usr_t
```

## Gotchas
- `nofail`: the VM still boots without the disk (no emergency mode); the mount point is then an empty directory.
- `systemctl daemon-reload` after editing fstab: systemd turns each line into a `.mount` unit (`opt-splunk.mount`).
- Re-running `mklabel` writes a new empty partition table: harmless before `mkfs`, destroys data after.
- An empty 64 GB XFS shows ~0.5 GB used: metadata and log, not data.
- fstab fields 5–6: `0 0` like the image's `/boot` line; `fsck.xfs` does nothing at boot (Microsoft's example uses `1 2`).

## Verify / troubleshoot
```bash
# guest
findmnt /opt/splunk; systemctl is-active opt-splunk.mount; ls -Zd /opt/splunk; sudo blkid /dev/nvme0n2p1
# laptop (WSL), read-only: caching and delete option as Azure sees them
az vm show -g rg-splunklab-gwc -n <vm> --subscription "Samir" \
  --query "storageProfile.dataDisks[].{name:name, lun:lun, caching:caching, del:deleteOption}" -o table
```

## Official docs
- Attach a data disk (portal): <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/attach-disk-portal>
- Disk types (E6 limits): <https://learn.microsoft.com/en-us/azure/virtual-machines/disks-types>
- Disk bursting: <https://learn.microsoft.com/en-us/azure/virtual-machines/disk-bursting>
- Disk performance and caching: <https://learn.microsoft.com/en-us/azure/virtual-machines/disks-performance>
- NVMe on Linux: <https://learn.microsoft.com/en-us/azure/virtual-machines/nvme-linux>

## Related
- ADR-039, build log entries 9–10, runbook [`splunk-install-rocky.md`](../../docs/runbooks/splunk-install-rocky.md)
  section 1, [`vm-images-and-sizes.md`](vm-images-and-sizes.md)
