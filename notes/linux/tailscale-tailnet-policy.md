# Tailscale tailnet policy (tags, grants, auto-approvers, tests)

> Verified on: Tailscale admin console (Personal plan), 2026-11-23; `gw-01` joined and tested 2026-11-24 (Tailscale 1.104.7) · Status: Reviewed

## What it is
- The **tailnet policy file** (HuJSON) decides who may tag devices, who may reach what, and which routes are approved
  automatically. It lives in the admin console (*Access controls › JSON editor*). Our source of truth is the repo copy
  [`infra/tailscale/policy.hujson`](../../infra/tailscale/policy.hujson) (ADR-032).
- DNS settings (MagicDNS, split DNS) are **not** in the policy file: they're on the console's *DNS* page.

## Why it matters
- The default policy is **allow-all**: every device can reach every device. `gw-01` has a public IP, so it must not be
  able to open connections to the laptop.
- Without auto-approval, every `gw-01` rebuild needs manual route clicks, and a forgotten /32 silently breaks split DNS.

## How
```hujson
// infra/tailscale/policy.hujson (shortened)
"tagOwners":     { "tag:subnet-router": ["autogroup:admin"] },          // tag must exist before a key can use it
"grants": [                                                             // deny by default; one-way (src → dst)
  {"src": ["autogroup:member"], "dst": ["10.10.0.0/16"],      "ip": ["*"]},
  {"src": ["autogroup:member"], "dst": ["168.63.129.16/32"],  "ip": ["udp:53", "tcp:53"]},
  {"src": ["autogroup:member"], "dst": ["tag:subnet-router"], "ip": ["tcp:22", "icmp:*"]},
],
"autoApprovers": { "routes": {                                          // one key per route
  "10.10.0.0/16":     ["tag:subnet-router"],
  "168.63.129.16/32": ["tag:subnet-router"] } },
"tests": [ {"src": "tag:subnet-router", "deny": ["<admin-email>:22"]} ] // checked on every save
```
| Term | Meaning |
|---|---|
| Tag (`tag:subnet-router`) | Device identity for servers. Replaces user identity; **node key expiry off** by default |
| `autogroup:member` | Devices of users in the tailnet (not tagged devices) |
| `autogroup:self` | The same user's own devices (only with a user/group/autogroup `src`) |
| Auth key | One-off or reusable, ephemeral, pre-approved, tags, 1–90 days. A used key's expiry doesn't affect the device |
| Split DNS | *DNS › Nameservers › Custom*, "Restrict to domain": only that suffix goes to that nameserver |

Auth key for `gw-01`: **one-off, not ephemeral, tag `tag:subnet-router`, 1 day, pre-approved**. Generate it at build
time and type it only into Run Command (never chat, never a file).

## How a connection forms (control plane vs data plane)
| | Control plane (console / coordination server) | Data plane (`tailscaled` on each device) |
|---|---|---|
| Job | Phone book + rulebook: identities, public keys, 100.x IPs, policy, route approval, DNS settings | Encrypted WireGuard tunnels **directly between devices** |
| Sees traffic? | No | Only the two endpoints can decrypt |

1. Each device creates a WireGuard key pair. The private key never leaves the device.
2. Login: users with their account; `gw-01` with the tagged auth key. The control plane assigns a 100.x address
   (100.64.0.0/10, RFC 6598 shared space, never routed on the internet) and auto-approves the routes.
3. Each device gets a **netmap**: its allowed peers' keys, addresses, endpoints and routes. The laptop then sends
   `10.10.0.0/16` and `168.63.129.16/32` into the Tailscale adapter.
4. Tunnel: **direct** UDP to the peer's endpoint (`gw-01`: public IP:41641, NSG allows it); otherwise a **DERP**
   relay (still end-to-end encrypted).
5. `gw-01` decrypts, then forwards to VNet addresses out of `eth0` with SNAT (ADR-028).

- If the control plane is down: existing connections keep working (cached netmap). Joins, policy and route changes
  fail. VNet hosts behind the subnet router stay reachable.
- (Facts from Claude's explanation, 2026-11-24. "How Tailscale works": URL to verify)

### After a restart
- `gw-01` rejoins by itself after a deallocate/start (verified 2026-11-24): the state on the OS disk holds the keys and
  prefs (`tailscale debug prefs`: `WantRunning`, `AdvertiseRoutes`, `CorpDNS`), key expiry is off, the node isn't
  ephemeral. The one-off auth key is not needed again.
- While `gw-01` is down, the laptop loses `10.10.0.0/16` **and** `splunklab.internal` names, so it starts first and
  stops last (`scripts/`).

### Direct or relayed: `tailscale netcheck` (both ends, 2026-11-24)
| | `gw-01` | Laptop |
|---|---|---|
| `MappingVariesByDestIP` | `false` (1:1 public IP) | **`true`** (hard NAT: another public port for each destination) |
| `PortMapping` | none | none |

Direct works because `gw-01` accepts UDP 41641 from any source (`Allow-Tailscale-Direct-In`, ADR-024). Between two hard
NATs, expect a DERP relay. (Reading of the output: Claude, 2026-11-24; hard NAT page last checked 2026-11-21.)

### MagicDNS vs split DNS (verified 2026-11-24 on Windows)
| Name | Answered by | Result |
|---|---|---|
| `gw-01` | Tailscale's local resolver, from the netmap (MagicDNS) | CNAME to the MagicDNS name, tailnet address, TTL 0 |
| `gw-01.splunklab.internal` | Azure Private DNS, query forwarded through the tunnel (split DNS) | 10.10.5.10, TTL 10 |

`Get-DnsClientNrptPolicy` shows both namespaces, and the reverse zones of the tailnet ranges, pointing to Tailscale's
local resolver. There is no reverse rule for 10.10.x.x.

## Gotchas
- **Windows `nslookup` ignores Tailscale's split DNS.** The Windows app adds NRPT rules; `nslookup` asks the adapter's
  server directly (e.g. a public resolver) and gets NXDOMAIN. Test with `Resolve-DnsName` (PowerShell) or WSL `getent hosts`.
- **Placeholders:** `<admin-email>` means replace *including* the brackets, or the tests fail with
  `want: Accept, got: Drop` (ISS-015).
- **Grants-only = deny by default:** verified by our save-time tests (2026-11-23). The ACL docs only say that "no
  `acls` section" means allow-all.
- Pair every deny test with an accept test. A deny test against an unknown user passes trivially.
- Tests can't use `*` or CIDRs, so naming your own devices needs your email. Keep it in the console only (public repo).
- `autoApprovers` only apply at the **first** advertisement: the device must already carry the tag (tagged key and
  `--advertise-routes` in the same `tailscale up`).
- **Ephemeral nodes** are removed 30–60 min after their last activity. Never ephemeral for a VM that sits deallocated.
- Split DNS answers only **fully qualified** names (`gw-01.splunklab.internal`). A short `gw-01` is answered by
  MagicDNS with the tailnet address.
- A grant permits traffic; it doesn't approve routes (and vice versa).

## Verify / troubleshoot
- Console › Access controls › **Tests**; **Preview rules** before saving.
- Console › Machines › device › **Subnets**: routes approved?
- On a client:
  - `tailscale status`: `gw-01  tagged-devices  linux`
  - `tailscale ping gw-01`: `via <ip>:41641` means direct; `via DERP(xxx)` means relayed
- Routes and DNS from the laptop: `ping 10.10.5.10`, `Resolve-DnsName gw-01.splunklab.internal` (PowerShell), or
  `getent hosts gw-01.splunklab.internal` (WSL). All verified 2026-11-24.

## Official docs
- Policy syntax (`tagOwners`, `autoApprovers`, `tests`): <https://tailscale.com/kb/1337/policy-syntax>
- Grants: <https://tailscale.com/kb/1324/grants> · Grants syntax: <https://tailscale.com/kb/1538/grants-syntax>
- Tags: <https://tailscale.com/kb/1068/tags> · Key expiry: <https://tailscale.com/kb/1028/key-expiry>
- Auth keys: <https://tailscale.com/kb/1085/auth-keys> · Ephemeral nodes: <https://tailscale.com/kb/1111/ephemeral-nodes>
- Subnet routers: <https://tailscale.com/kb/1019/subnets> · ACLs (default policy): <https://tailscale.com/kb/1018/acls>
- (all verified 2026-11-23 via docs-verifier)

## Related
- ADR-012, ADR-028, ADR-029, ADR-032 · ISS-015 · [`network.md`](../../docs/architecture/network.md) (Tailscale design)
