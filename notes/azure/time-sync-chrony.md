# Time sync on Azure Linux VMs (chrony + PHC)

> Verified on: Rocky Linux 9.9, chrony 4.8 / Azure, 2026-11-26 · Status: Draft

## What it is
Azure exposes the host's clock to the VM as a PTP hardware clock, `/dev/ptp_hyperv`. chrony reads it as a local
reference clock (`refclock PHC`): microsecond accuracy, no network needed. Internet NTP servers are the backup.

## Why it matters
- Splunk 10.6: synchronize the clocks on all machines in distributed deployments (bundle replication, searches,
  manager-peer timing). Nothing is stated for a standalone instance, but `_indextime` and event correlation still
  rely on a correct clock.
- The RESF image already ships Microsoft's config; we changed only `makestep` (ADR-042).

## How
```
# <vm>: /etc/chrony.conf (RESF image defaults + ADR-042)
refclock PHC /dev/ptp_hyperv poll 3 dpoll -2 offset 0 stratum 2   # image default = Microsoft's line
pool 2.rocky.pool.ntp.org iburst                                   # internet sources, out through the NAT gateway
makestep 1.0 -1                                                    # image default was "makestep 1.0 3"
```
```bash
# <vm>: chrony.conf is read only at start
sudo systemctl restart chronyd
```

## Gotchas
- Always `/dev/ptp_hyperv` (the symlink), never `/dev/ptp0`: another driver can also create `/dev/ptp*` devices.
- `makestep 1.0 3` = step only during the first 3 updates, then slew (adjust gradually). `-1` = step whenever more than
  1 s off (Microsoft's recommendation). chrony's docs warn that stepping after boot can move time backwards under
  running programs. On Azure the usual case, a VM paused during maintenance, steps forward (Claude's understanding,
  not re-verified).
- Right after a restart, PHC0 shows `#?` with `Reach 3` (too few samples) and an internet server can be selected for
  a minute or two.
- Keep the pool: chrony compares sources. Falling back and spotting a lying source (falseticker) need more than one.

## Verify / troubleshoot
```bash
# <vm>
chronyc sources        # "#* PHC0": # = local reference clock, * = selected; "^-" = NTP server, not used
chronyc tracking       # Reference ID ... (PHC0); System time in µs; Leap status : Normal
cat /sys/class/ptp/*/clock_name                  # hyperv
```
- `Reach` is an octal record of the last 8 polls: `377` = all 8 answered.

## Official docs
- Azure, time sync for Linux VMs: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/time-sync>
- chrony 4.8: [chrony.conf(5)](https://chrony-project.org/doc/4.8/chrony.conf.html),
  [chronyc(1)](https://chrony-project.org/doc/4.8/chronyc.html)
- Splunk 10.6, indexer cluster requirements (clock sync): <https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/deploy-the-indexer-cluster/system-requirements-and-other-deployment-considerations-for-indexer-clusters>

## Related
- ADR-023 (outbound via NAT gateway), ADR-042 · [`nat-gateway.md`](nat-gateway.md) ·
  [`../linux/splunk-os-prep.md`](../linux/splunk-os-prep.md)
