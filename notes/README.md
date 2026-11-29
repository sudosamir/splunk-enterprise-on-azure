# Notes index

Lookup cards, not essays. Drafted by Claude from what we actually did, **reviewed and edited by Samir**.
Template: [`docs/templates/note.md`](../docs/templates/note.md) · Create/update with `/write-note <area>/<topic>`.

Status: **Draft** (not yet reviewed) · **Reviewed** (Samir confirmed).

## Splunk (`notes/splunk/`)
| Topic | File | Blueprint § | Status | Last verified |
|---|---|---|---|---|
| Splunk 10.6 install on Rocky 9: RPM scripts, admin seed, first start, systemd | [`splunk/install-and-first-start.md`](splunk/install-and-first-start.md) | 1 | Draft | 2026-11-27 |
| Config files: `$SPLUNK_HOME` layout, precedence (per key, `[default]`, ASCII app order), `btool --debug`, `_configtracker` | [`splunk/config-files-precedence.md`](splunk/config-files-precedence.md) | 3, 1 | Reviewed | 2026-11-29 |
| *(next in Phase 2: indexes, licensing, users-roles-auth, forwarders, props-transforms, …)* | | | | |

## Azure (`notes/azure/`)
| Topic | File | Status | Last verified |
|---|---|---|---|
| Outbound access and private subnets | [`azure/outbound-and-private-subnets.md`](azure/outbound-and-private-subnets.md) | Reviewed | 2026-11-21 |
| Cost and budgets | [`azure/cost-and-budgets.md`](azure/cost-and-budgets.md) | Reviewed | 2026-11-23 |
| Network security groups (NSGs) | [`azure/nsg.md`](azure/nsg.md) | Reviewed | 2026-11-21 |
| VM images and sizes | [`azure/vm-images-and-sizes.md`](azure/vm-images-and-sizes.md) | Reviewed | 2026-11-22 |
| Accelerated networking (MANA) on Rocky 9: VF must stay unmanaged, `60-net.rules` mask | [`azure/accelerated-networking-mana.md`](azure/accelerated-networking-mana.md) | Reviewed | 2026-11-24 |
| Serial Console rescue (GRUB, `rd.break`, chroot) | [`azure/serial-console-rescue.md`](azure/serial-console-rescue.md) | Reviewed | 2026-11-24 |
| VNets, subnets and routes (effective routes, next hop *None*) | [`azure/vnet-subnets.md`](azure/vnet-subnets.md) | Reviewed | 2026-11-24 |
| NAT gateway: Standard vs StandardV2, build and verify | [`azure/nat-gateway.md`](azure/nat-gateway.md) | Draft | 2026-11-26 |
| cloud-init custom data (`bootcmd`, first boot, ASCII-only in the portal) | [`azure/cloud-init-custom-data.md`](azure/cloud-init-custom-data.md) | Draft | 2026-11-26 |
| Data disks: Standard SSD limits, host caching, LUN → NVMe, partition/XFS/fstab | [`azure/data-disks.md`](azure/data-disks.md) | Draft | 2026-11-26 |
| Time sync: chrony + PHC refclock (`/dev/ptp_hyperv`), `makestep`, reading `chronyc` | [`azure/time-sync-chrony.md`](azure/time-sync-chrony.md) | Draft | 2026-11-26 |
| *(planned, Phase 1: run-command, private-dns, …)* | | | |

## Linux (`notes/linux/`)
| Topic | File | Status | Last verified |
|---|---|---|---|
| Tailscale tailnet policy (tags, grants, auto-approvers, tests) | [`linux/tailscale-tailnet-policy.md`](linux/tailscale-tailnet-policy.md) | Reviewed | 2026-11-24 |
| Tailscale subnet router (`gw-01`: forwarding, routes, SNAT) | [`linux/tailscale-subnet-router.md`](linux/tailscale-subnet-router.md) | Reviewed | 2026-11-24 |
| Splunk OS prep: THP, limits (systemd drop-in), mount ordering, `splunk` account | [`linux/splunk-os-prep.md`](linux/splunk-os-prep.md) | Draft | 2026-11-27 |
| firewalld on Splunk nodes (offline check, service files, NSG + host, which layer blocks) | [`linux/firewalld.md`](linux/firewalld.md) | Draft | 2026-11-27 |
