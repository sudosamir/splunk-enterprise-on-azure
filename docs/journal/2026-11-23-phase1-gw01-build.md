# 2026-11-23: Phase 1 gw-01 build (tailnet policy, DNS zone, gw-01; bootstrap blocked)

- **Phase:** 1, build log steps 5–6 (Tailscale prep, Private DNS zone, `gw-01`)
- **Session goal:** reach `gw-01` over the tailnet: Tailscale prep, DNS zone, `gw-01` build, tests. **Partly
  reached:** everything up to the Tailscale bootstrap is built; the bootstrap is blocked by ISS-016.

## What we did
- **Start:** lab check clean (0 of 33 vCPUs, no VMs). Answered the open Check: the Cost analysis forecast extrapolates
  recent history, so it stayed high after the pre-lab RGs were deleted. docs-verifier confirmed the forecast model
  (time-series linear regression, 28-day lookback for a month) and the 8–24 h data delay (MCA). Added a "forecast lags
  changes" gotcha to `cost-and-budgets`. The November total was still €13.18; the forecast dropped from €21.50 to €20.75.
- **Tailscale prep (ADR-032):**
  - docs-verifier checked tags, auth keys, route approval and the grants syntax.
  - Corrections from the docs: the console now approves routes under *Machines › device › Subnets*, and the /32 needs
    its own `autoApprovers` entry.
  - Samir chose all three recommendations: `autoApprovers`, least-privilege grants, and the policy file in the repo
    ([`infra/tailscale/policy.hujson`](../../infra/tailscale/policy.hujson)).
  - The tailnet was brand new: no devices, default allow-all policy. The console now lives at `console.tailscale.com`.
  - The first save was rejected (ISS-015: placeholder brackets kept). The second save passed both tests. That proves a
    grants-only policy is deny by default; the ACL docs left that open.
- **Build log 5: Private DNS zone `splunklab.internal`.**
  - The portal path is now *Network foundation › DNS › Private DNS zones*.
  - The create wizard has a Virtual Network Links tab, but we skipped it by mistake. The link
    `link-vnet-splunklab-gwc` (autoregistration on) was added afterwards.
  - The link form has no tags field, so Samir added the tags with `az tag update --operation Merge` (Merge keeps the
    policy's `created-on` tag).
- **Build log 6: `gw-01`.**
  - Built in the portal's preview Create-VM experience.
  - Portal defaults we had to change: the image (Ubuntu → the official RESF card, Rocky Linux 9 x64 Gen2), public
    inbound ports (SSH 22 → None), the OS disk (Premium → Standard SSD) and the NIC NSG (→ None).
  - Samir created a dedicated key, `~/.ssh/splunk-lab` (ed25519, passphrase).
  - CLI checks: exactVersion 9.9.20261112, Trusted launch, NVMe, `pip-gw-01` Standard/Static/no zone.
  - DNS autoregistered `gw-01` → 10.10.5.4.
  - The static IP 10.10.5.10 was set on the NIC afterwards (the wizard can't). Resource health shows that change is a
    deallocate/start. The DNS record followed it to .10 (verified).
  - Auto-shutdown deliberately left off for now (Samir's call); it gets added on the blade later.
- **Tailscale side:**
  - Laptop `mrsudo` joined as a user device.
  - Split DNS `splunklab.internal` → 168.63.129.16, MagicDNS on.
  - The policy and the DNS settings live in the console; the policy also lives in the repo.
- **Bootstrap attempt:**
  - Part 1 ([`gw-01-bootstrap.sh`](../../infra/tailscale/gw-01-bootstrap.sh), no secrets) waited 22 min in Run Command.
  - The agent had gone "unresponsive"; no extension handler ever arrived.
  - Systematic debugging from the serial log (boot diagnostics): since the IP change, the MANA VF `eth1` gets
    10.10.5.10 and the preferred routes on every boot. Boot 3 (Samir's start) confirmed it, and its agent never
    became Ready.
  - `gw-01` deallocated; the Run Command was marked Failed. ISS-016 (Open).
- Samir asked what the bootstrap script does; explained part by part (IP forwarding, `tailscaled`, first-boot checks,
  why it's split from the secret-bearing part 2).

## What I learned
- (Samir) "Learned Tailscale grants and debugging with the serial log."

## Confusing / to revisit
- (Samir) Questions saved for **after `gw-01` really connects**:
  - how the repo policy file relates to the console
  - how a Tailscale connection really forms
  - Tailscale DNS
- Open Checks:
  - Why do `gw-01`'s SSH replies reach the laptop without a grant from `tag:subnet-router`?
  - Will `gw-01` rejoin the tailnet by itself after a deallocate/start?

## Problems
- ISS-015: Tailnet policy save rejected: test placeholder kept its angle brackets (Resolved)
- ISS-016: `gw-01` VM agent unresponsive after the private-IP change; MANA VF `eth1` got an IP (**Open**)
- Two read-only CLI calls were declined at the permission prompt (a compound check, then `az resource list`).
  Lesson: one plain lookup per call, so the prompt is easy to read. The tags on the NIC, disk and `pip-gw-01` are
  still unchecked (TODO in build log 6).
- The leak check flagged the four-part agent version (2.16.x.x) as an IPv4 address; shortened to `2.16` instead of
  bypassing it.

## Decisions
- ADR-032: Tailnet policy: tagged subnet router, least-privilege grants, auto-approved routes (**Accepted**)
- Small choices recorded in the build log: VNet link name `link-vnet-splunklab-gwc`; `role=gateway` for `gw-01` and
  its resources; `pip-gw-01` with no zone; Auto-shutdown deferred (ADR-027 unchanged).

## Notes written or updated
- `notes/azure/cost-and-budgets.md` (forecast lag gotcha)
- `notes/linux/tailscale-tailnet-policy.md` (new, Draft)

## Lab state at end of session
- Running VMs: none (`gw-01` deallocated) · vCPU usage: 2 of 33 · Anything billing: OS disk, `pip-gw-01`, DNS zone
  (≈ $5.35/month together).

## Next steps
1. ISS-016: docs-verifier on MANA + cloud-init/NetworkManager. Then either in-guest evidence through the serial
   console and a fix, or recreate `gw-01` with the IP set at creation. Test a deallocate/start either way.
2. Run Command part 1, auth key, part 2 (`tailscale up`); the routes should auto-approve.
3. Tests: SSH over the tailnet, split DNS, `dnf update`; Auto-shutdown on the blade.
