# firewalld on Splunk nodes

> Verified on: Rocky Linux 9.9, firewalld 1.3.4 / Azure, 2026-11-26 · Status: Draft

## What it is
The host firewall: firewalld is the front end, nftables filters in the kernel. A **zone** holds the allowed services
and ports; an interface without its own zone uses the default zone (`public`).

## Why it matters
- A second gate **on the host**, behind the NSG at the subnet edge: only ports you deliberately open are reachable,
  whatever splunkd happens to listen on. One wrong NSG rule no longer exposes everything.
- All tailnet traffic arrives SNATed from `gw-01` 10.10.5.10 (ADR-028): rules go by port, not by your laptop's IP.
- The RESF Azure image doesn't ship firewalld: it is installed on every Splunk node (ADR-044).

## How
```bash
# <node>: install, check the zone OFFLINE before starting (ssh must be listed), start, trim to ssh
sudo dnf install -y firewalld
sudo firewall-offline-cmd --list-all
sudo systemctl enable --now firewalld
sudo firewall-cmd --permanent --zone=public --remove-service=cockpit --remove-service=dhcpv6-client
sudo firewall-cmd --reload
sudo firewall-cmd --list-services                    # ssh
```
```bash
# <node>: later, per role. One possible form; TODO (phase 2): service file vs --add-port, decided at port 8000
sudo firewall-cmd --permanent --zone=public --add-port=8000/tcp
sudo firewall-cmd --reload
```

## Gotchas
- `--permanent` writes `/etc/firewalld/zones/public.xml` but isn't active until `--reload`. Without `--permanent`
  the change is runtime-only and gone at the next reload or reboot.
- Starting firewalld with a zone that lacks `ssh`: your current session survives (established connection), new ones
  fail. Break-glass: Azure serial console. Hence `firewall-offline-cmd` first.
- Every Splunk port is opened **twice**: NSG and firewalld (`docs/architecture/network.md` port table, both columns).
- RHEL's `public` default is `cockpit dhcpv6-client ssh`. cockpit isn't installed on the image and the VNet is
  IPv4-only, so both were removed. Re-add `dhcpv6-client` if the VNet ever gets IPv6.
- `fe80::…` on `eth0` is a kernel IPv6 link-local address, not DHCPv6.
- `eth1` (the MANA VF, ADR-034) isn't in a zone: it carries traffic underneath `eth0`; unzoned interfaces use the
  default zone anyway.

## Verify / troubleshoot
```bash
# <node>
sudo firewall-cmd --state; sudo firewall-cmd --get-active-zones; sudo firewall-cmd --list-all
sudo nft list ruleset | less          # what the kernel actually enforces
ss -tlnp                              # what is listening: compare with what is open
```
- From the laptop: the VM agent still reports `Ready`
  (`az vm get-instance-view … --query "instanceView.vmAgent.statuses[0].displayStatus"`).
- "Allowed in the NSG but times out": check firewalld second, then whether anything listens (`ss -tlnp`).

## Official docs
- firewalld documentation: <https://firewalld.org/documentation/> (URL to verify)

## Related
- ADR-024, ADR-028, ADR-044 · [`../azure/nsg.md`](../azure/nsg.md) ·
  [`docs/architecture/network.md`](../../docs/architecture/network.md) · [`splunk-os-prep.md`](splunk-os-prep.md)
