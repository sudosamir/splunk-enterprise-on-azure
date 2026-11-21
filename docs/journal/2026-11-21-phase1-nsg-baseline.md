# 2026-11-21: Phase 1 NSG baseline

- **Phase:** 1, step 4 (NSGs)
- **Session goal:** design the NSG rule matrix, decide UDP 41641 for `gw-01`, build the 5 NSGs and attach them.

## What we did
- **Start:** the lab check was clean (0 of 33 vCPUs, no VMs). The quota list showed **Bsv2/Basv2/Bpsv2 = 0**, an
  input for the `gw-01` size decision.
- **Docs first:** Samir read the NSG overview, "How NSGs filter network traffic" and Tailscale KB 1082.
- **How Claude asks questions** (now in `.claude/rules/mentoring.md`, at Samir's request): Checks are plain chat
  text, answered in Samir's own words. Decisions that affect the project are tappable, recommended option first.
- **Checks:**
  - Q1, no NSG vs default rules: wrong.
  - Q2, the NSG can't see inside the Tailscale tunnel: right.
  - Q3, bootstrap without an inbound connection: half right (the answers are Run Command and the serial console).
  - Q4, which source IP the Splunk NSGs see with SNAT: wrong (it's 10.10.5.10).
  - Later, statefulness: wrong (thought replies needed an outbound rule).
- **Decisions** (Samir picked the recommended option each time):
  - allow UDP 41641 to `gw-01`
  - Run Command bootstrap
  - SSH source 10.10.5.10/32
  - default outbound rules
  - rule set including ICMP from `gw-01`

  Together these became **ADR-024 (Accepted)**.
- **docs-verifier** checked 15 claims. What it corrected or added:
  - A Standard public IP is closed to inbound traffic without an NSG, so Claude's "no NSG = no filtering" was too broad.
  - The Deny at 4000 also blocks traffic within a subnet.
  - Run Command is non-interactive, so the Tailscale login needs an auth key. It also needs the VM agent, and no
    doc says whether the Rocky image includes it.
  - Microsoft lists CIQ as the Rocky publisher.
- **Build:**
  - `nsg-access`, `nsg-mgmt` and `nsg-idx` in the portal; `nsg-search` and `nsg-ingest` with an az CLI script
    (Samir's request; a noted exception to ADR-010's portal-first approach).
  - The portal ⚠ warnings on `Deny-VNet-Inbound` were checked against the 168.63.129.16 doc: only load balancer
    health probes are affected, so the rule set was kept as is.
- **Verification:** Samir ran the CLI check: rules match the matrix, 5 tag keys per NSG, each subnet has its NSG,
  and all subnets are still private.
- The leak check flagged two prose lines as secret assignments (ISS-011); reworded.

## What I learned
- (Samir) "I learned a lot about network security groups: what they are, how to create them, how to create inbound
  and outbound rules, their parameters, priorities, and attaching NSGs to the subnets we created previously.
  Amazing session!"

## Confusing / to revisit
Claude's observation from the checks, for Samir to confirm. All three are in the Gotchas section of `notes/azure/nsg.md`:
- **No NSG vs an NSG with only the default rules.** Default rules exist only inside an NSG, and `AllowVnetInBound`
  lets all VNet traffic through.
- **Source IP through the subnet router.** With SNAT on, the Splunk NSGs see `gw-01` (10.10.5.10), not the laptop's
  100.x address.
- **Statefulness.** Replies need no outbound rule; write rules on the listening side only.

## Problems
- ISS-011: Leak check flagged prose as a secret assignment.

## Decisions
- ADR-024: NSG baseline and gw-01 inbound access (**Accepted**). It also records keeping `Deny-VNet-Inbound`
  despite the portal ⚠, since the lab has no load balancer.

## Notes written or updated
- `notes/azure/nsg.md` (Draft)

## Lab state at end of session
- Running VMs: none · vCPU usage: 0 of 33 · Anything billing: nothing (NSGs are free)

## Next steps
1. Samir: review the Draft notes (outbound, cost, NSG); check on 2026-11-22/23 that the November cost stopped near €13.
2. `gw-01` decisions → ADRs: size, image (RESF vs CIQ, VM agent), DNS approach, auto-shutdown, SNAT.
3. Tailscale prep: `tag:subnet-router`; the auth key is generated only at build time.
4. Build `pip-gw-01` + `gw-01` (first billing resources), Run Command bootstrap, tests; then the lab scripts.
