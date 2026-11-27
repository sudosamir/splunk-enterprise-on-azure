# firewalld on Splunk nodes

> Verified on: Rocky Linux 9.9, firewalld 1.3.4 / Azure, 2026-11-26; service files and logging 2026-11-27 ·
> Status: Draft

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
# <node>: Splunk ports, per role, as named service files (ADR-045; repo: splunk/install/firewalld/<name>.xml)
# copy the repo file to /etc/firewalld/services/splunk-web.xml with sudo tee, then:
sudo firewall-cmd --check-config && echo "config OK"   # stop on any error
sudo firewall-cmd --reload                               # firewalld doesn't watch the directory
sudo firewall-cmd --info-service=splunk-web              # ports: 8000/tcp
sudo firewall-cmd --permanent --zone=public --add-service=splunk-web
sudo firewall-cmd --reload
sudo firewall-cmd --zone=public --list-services        # splunk-web ssh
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
- Service file XML: **never `--` inside a comment** (illegal in XML; firewalld rejects the whole file, ISS-022).
  `/etc/firewalld/services/` overrides `/usr/lib/firewalld/services/` and is root-only (`sudo ls`).
- Target `default` (zone `public`): unmatched packets are **rejected**, but ICMP is allowed implicitly, so ping works.
- Behind `gw-01` a REJECT looks like a **timeout** in the browser (the ICMP reject doesn't come back through the
  Tailscale hop; the SYN is retransmitted after 1, 2, 4 s). Ask the host, not the browser (below).
- firewalld ships no Splunk service.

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
- **Which layer blocks?** Log what firewalld rejects, retry from the laptop, read the kernel log:
  ```bash
  # <node>
  sudo firewall-cmd --set-log-denied=unicast           # runtime + permanent, reloads firewalld
  sudo journalctl -kf | grep --line-buffered -E 'REJECT|DROP'
  #   filter_IN_public_REJECT: ... SRC=10.10.5.10 DST=<node-ip> ... PROTO=TCP ... DPT=<port> ... SYN  -> firewalld
  #   no line at all                                                                                  -> NSG
  sudo firewall-cmd --set-log-denied=off
  ```

## Official docs
- firewall-cmd(1): <https://firewalld.org/documentation/man-pages/firewall-cmd.html> (verified 2026-11-27)
- firewalld.service(5): <https://firewalld.org/documentation/man-pages/firewalld.service.html> (verified 2026-11-27)
- Zone targets: <https://firewalld.org/documentation/zone/options.html> (verified 2026-11-27)
- Directories: <https://firewalld.org/documentation/configuration/directories.html> (verified 2026-11-27)
- The firewalld.org pages follow current upstream; the host runs 1.3.4.

## Related
- ADR-024, ADR-028, ADR-044, ADR-045, ISS-022 · [`../azure/nsg.md`](../azure/nsg.md) ·
  [`docs/architecture/network.md`](../../docs/architecture/network.md) · [`splunk-os-prep.md`](splunk-os-prep.md)
