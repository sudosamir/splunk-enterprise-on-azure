# 2026-11-21: Phase 1 network foundations

- **Phase:** 0 → 1 (closed Phase 0; Phase 1 decisions, budget, RG, VNet)
- **Session goal:** settle the decisions that block the first resource (outbound ADR, ADR-022), then start building.

## What we did
- **Closed Phase 0:**
  - Confirmed the scaffold was already committed and pushed, the pre-commit hook is on (`core.hooksPath = .githooks`),
    and `check-public-safe.sh --all` is clean (48 files).
  - `status.md` had gone stale (it still said "first commit pending"): the commits came after it was last written.
- **Scope talk:** walked through the roadmap; agreed on Azure depth: enough to build, secure, troubleshoot and pay for
  the infrastructure Splunk runs on. Networking deepest; Entra ID, load balancers, peering, Bastion etc. skipped.
- **Outbound internet → ADR-023 (Accepted):** NAT gateway for the Splunk subnets + Standard public IP on `gw-01`
  (option C).
  - Prices verified via the Azure Retail Prices API.
  - Samir said cost is not a constraint, so we picked the option that follows both Microsoft (NAT gateway) and
    Tailscale (public IP on the subnet router) guidance.
  - The NAT gateway is deferred to Phase 2 (just before the first Splunk VM), since `gw-01` doesn't use it and it bills 24/7.
- **ADR-022 accepted** (naming, tags, IP plan, `labadmin`), plus names for the outbound resources and a `role` tag
  convention for non-VM resources (`shared` for the RG, `network` for network resources).
- **Budget (build log entry 1):**
  - Cost Management works on this subscription (Plan: Azure Plan, cost data visible).
  - Created `budget-splunklab-monthly`: €50/month, alerts at 50/80/100 % actual and 100 % forecast, personal email.
  - The global Cost Management page opened at the *Tenant Root Group* management group scope. Starting from the
    subscription avoids that.
- **Resource group `rg-splunklab-gwc` (entry 2)** and **VNet `vnet-splunklab-gwc` with 5 private /24 subnets
  (entry 3)**, built in the portal.
  - Verified with az CLI: all subnets `defaultOutboundAccess = False`.
  - The inherited policy added `created-on`, and Azure auto-created `NetworkWatcherRG`.
- **Tag bug found by the CLI:** the key `"owner "` had a trailing space (ISS-010). Fixed in the portal; verified with
  `az tag list`.
- **Notes drafted:** outbound/private subnets, cost/budgets.

## What I learned
- (Samir) What types of networks there are in Azure and what the default one is, how to build a private one and how
  to create private subnets. A solid starting point.

## Confusing / to revisit
- Inbound (how I connect) vs outbound (how VMs reach the internet) in a private network was confusing at first
  ("don't I need a Bastion?"). Cleared up by separating the two directions. Nothing else flagged as shaky.

## Problems
- ISS-010: Tag key saved with a trailing space (`"owner "`).

## Decisions
- ADR-022: Naming, tagging, address plan and admin user (Proposed → **Accepted**).
- ADR-023: Outbound internet: NAT gateway for Splunk subnets, public IP on gw-01 (**Accepted**).

## Notes written or updated
- `notes/azure/outbound-and-private-subnets.md` (Draft)
- `notes/azure/cost-and-budgets.md` (Draft)

## Lab state at end of session
- Running VMs: none · vCPU usage: 0 of 33 · Anything billing: nothing (RG, VNet, subnets and budget are free)

## Next steps
1. Samir: review the two Draft notes; check the November cost has stopped near €13 (old resources deleted).
2. Design the NSG rule matrix in `docs/architecture/network.md` (Phase 1 focus: `nsg-access`), then build NSGs (step 4).
3. Decide `gw-01` size (B1s vs B1ls, B-series v1 deployability) and the DNS approach → ADRs.
4. Build `gw-01` + `pip-gw-01`, Tailscale subnet router, test auto-shutdown deallocation.
