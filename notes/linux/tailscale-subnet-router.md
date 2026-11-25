# Tailscale subnet router on Rocky Linux 9 (`gw-01`)

> Verified on: Rocky Linux 9, Tailscale 1.104.7, 2026-11-24 · Status: Reviewed

## What it is
A tailnet device that advertises routes to a network behind it, so devices **without** Tailscale stay reachable.
`gw-01` advertises `10.10.0.0/16` (the VNet) and `168.63.129.16/32` (Azure DNS, ADR-029).

## Why it matters
- It is the only way into the lab: the Splunk VMs have no public IP and no Tailscale (ADR-012).
- Tailscale recommends the client on every device where possible. We trade that for fewer moving parts on Splunk nodes.
- Single point of failure: `gw-01` starts first and stops last (`scripts/`).

## How
Three things must all be true. Each one fails silently without the others:
| Layer | What | Where |
|---|---|---|
| Kernel | IP forwarding on | `gw-01`, sysctl |
| Control plane | Routes advertised **and approved** | `tailscale up` + `autoApprovers` (ADR-032) |
| Policy | A grant that permits the traffic | [`policy.hujson`](../../infra/tailscale/policy.hujson) |

```bash
# gw-01, root (infra/tailscale/gw-01-bootstrap.sh, part 1)
cat > /etc/sysctl.d/99-tailscale.conf <<'EOF'
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF
sysctl -p /etc/sysctl.d/99-tailscale.conf

# gw-01, root (part 2, typed only in Run Command; the key never goes into a file)
tailscale up --auth-key=<redacted> --advertise-routes=10.10.0.0/16,168.63.129.16/32 --accept-dns=false

# gw-01, root: change the routes later (replaces the whole list; not run yet)
tailscale set --advertise-routes=<route1>,<route2>
```
- `--accept-dns=false`: `gw-01` keeps Azure DNS and doesn't take the tailnet's DNS settings.
- Windows, macOS, Android and iOS clients use the routes automatically. **Linux clients need**
  `tailscale set --accept-routes`.

### SNAT (on by default, ADR-028)
| | SNAT on (ours) | `--snat-subnet-routes=false` (Linux only) |
|---|---|---|
| Source the Splunk VM sees | 10.10.5.10 | The laptop's 100.x address |
| Reply route | `10.10.0.0/16` → VNet: works | 100.x → *None*: **dropped** without a custom route |
| Also needed in Azure | Nothing | NIC IP forwarding, routes on every Splunk subnet, new NSG sources |
| Cost for us | Syslog arrives with `gw-01` as source (Phase 3) | The setup above, and the /10 route is untested |

## Gotchas
- **firewalld** active on the router: masquerading may have to be allowed (`firewall-cmd --permanent --add-masquerade`,
  then `firewall-cmd --reload`). On `gw-01` firewalld is inactive.
- **Key expiry** is off for tagged devices by default. An untagged router drops off the tailnet when its key expires.
- A second router with the same routes (HA): don't use `--accept-routes` on the routers.
- Overlapping routes: the longest prefix wins and there is **no fallback** to a wider route when that router is down.
- A NAT gateway would force relays (hard NAT); `gw-01` has its own public IP and UDP 41641 open (ADR-023, ADR-024).

## Verify / troubleshoot
```bash
# gw-01
sysctl net.ipv4.ip_forward                 # = 1
tailscale debug prefs                      # WantRunning, AdvertiseRoutes, CorpDNS false, NoSNAT false
tailscale netcheck                         # NAT type, nearest DERP

# laptop
tailscale ping gw-01                       # "via <ip>:41641" = direct, "via DERP(xxx)" = relayed
ping 10.10.5.10                            # the route works
```
- Console › Machines › `gw-01` › **Subnets**: both routes approved?
- `gw-01` answers but a VM behind it doesn't: check the VM's NSG (source **10.10.5.10**), then its firewalld.

## Official docs
- Subnet routers: <https://tailscale.com/kb/1019/subnets> (page validated 2026-09-29, read 2026-11-24)
- Azure Linux VM: <https://tailscale.com/kb/1142/cloud-azure-linux>
- Site-to-site (return routes): <https://tailscale.com/kb/1214/site-to-site>

## Related
- ADR-012, ADR-023, ADR-024, ADR-028, ADR-029, ADR-032 · [`network.md`](../../docs/architecture/network.md#tailscale-design)
- [`tailscale-tailnet-policy.md`](tailscale-tailnet-policy.md) (policy, how a connection forms, DNS),
  [`../azure/vnet-subnets.md`](../azure/vnet-subnets.md)
- SPLK-1003: none
