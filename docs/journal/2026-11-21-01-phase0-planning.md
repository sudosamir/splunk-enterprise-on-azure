# 2026-11-21: Planning (sessions of 2026-11-20 and 2026-11-21)

- **Phase:** 0 (repo & memory system)
- **Session goal:** decide the lab's architecture and constraints, clean up the subscription, and scaffold the repo.

## What we did
- **Goals and resources:**
  - Primary goal: really learn Splunk Enterprise administration (and Azure basics) as an engineer.
  - SPLK-1003 is a side effect; portfolio repo; contribute to Splunk platform work at work.
  - Resources: official docs first (help.splunk.com for 10.x, Microsoft Learn), the Udemy admin course (9.x), and the blueprint PDF.
- **Topology discussion and corrections:**
  - **SPLK-1003 does not cover indexer or search head clustering** (SPLK-2002 topics). We still build both
    (Phases 4–5) for real-world value, but most exam topics land in Phases 2–3 (ADR-009).
  - **Two search heads cannot form a proper HA SHC.** Splunk requires at least three members for HA, so we
    start with one SH and grow to three (ADR-014).
  - Licensing: a **Developer license** on a single License Manager; everything else is a license peer. The free
    tier and trial don't fit a distributed lab (ADR-007).
  - Version: **10.6**, the current release, even though the course shows 9.x (ADR-005).
- **Management colocation:**
  - Two management VMs: `mgmt-01` = CM + Deployer, `mgmt-02` = DS + MC + LM.
  - Driven by "never colocate DS with CM" and "DS hosts other management roles only with ≤ 50 clients" (ADR-013).
- **Subnets:**
  - One VNet, one subnet per tier, NSG per subnet.
  - Learned that Azure's default `AllowVNetInBound` allows all intra-VNet traffic, so segmentation needs explicit denies (ADR-011).
- **Azure checks:**
  - Role: Owner with a condition.
  - Inherited policies: VM size allow-list capped at 2 vCPU / 8 GB, Standard SSD only, VPN Gateway denied, created-on tag.
  - Quotas: regional 10, families 10.
  - Image choice: official Rocky Linux 9 (ADR-003, ADR-006).
- **Quota request:** the first attempt showed another student's subscription and a permissions error, because the portal
  filter defaulted to the wrong subscription (ISS-001); the button was greyed out until a row was selected (ISS-005).
  Regional vCPUs were raised **10 → 33** (approved 2026-11-21, ADR-004).
- **Cleanup:**
  - 6 of 10 vCPUs were "used" by three deallocated old VMs (ISS-004).
  - All old resource groups were deleted; usage is now 0 of 33.
  - Portal lists looked stale because of the "all subscriptions" filter (ISS-007).
- **Repo scaffold (Phase 0):**
  - Claude Code conventions checked against code.claude.com/docs.
  - Repo, docs/memory system, rules, skills, `docs-verifier` agent, permissions, leak-check script + pre-commit hook created.
  - The Splunk, Azure and Tailscale source URLs cited in the ADRs were opened and checked.

## What I learned
- TODO (Samir): fill in, in your own words, at review time.

## Confusing / to revisit
- TODO (Samir): fill in at review time.

## Problems
- ISS-001…ISS-007 (all from the Azure setup and cleanup); see [`docs/issues.md`](../issues.md).
- ISS-008: an automated security review of the first commit showed the Claude Code allow rules let Bash read secrets
  (`grep -r`, `git diff --no-index`) and write files (`git … --output`). The first fix (path-based Bash denies)
  was still bypassable (ISS-009: `gh auth status --show-token`, git option abbreviations). Final fix: a narrow, exact
  allow list where everything else prompts.

## Decisions
- ADR-001…ADR-021 (Accepted) and ADR-022 (naming/tagging/IP plan, **Proposed**); see [`docs/decisions.md`](../decisions.md).

## New findings from source verification (2026-11-21), to keep in mind
- **B-series v1 is End of Life** (retiring 2028-11-15) and capacity-restricted since July 2026. Our policy allows only
  v1 B sizes. Test deployability with `gw-01` and keep the D2s_v3 fallback in mind (ADR-018).
- **Since 2026-04-01 the portal creates private subnets** (no default outbound access), so outbound is a must-decide in Phase 1.
- An Azure **NAT gateway is a hard NAT**, so Tailscale would use DERP relays behind it (ADR-012).
- **Tailscale subnet routers SNAT by default.** Remote syslog would appear to come from `gw-01` (ADR-012, ADR-016).
- Splunk 10.x renamed the deployment server **"agent management"**. Splunk advises **not to upgrade UFs to 10.6.0** (ADR-005).
- `minFreeSpace` lives in **server.conf** `[diskUsage]` (default 5000 MB), not indexes.conf.

## Notes written or updated
- None yet (notes start with Phase 1/2 topics).

## Lab state at end of session
- Running VMs: none · vCPU usage: 0 of 33 · Anything billing: nothing

## Next steps
1. Review the scaffold, enable the pre-commit hook, first commit and push.
2. Phase 1:
   - Verify outbound options and pricing → ADR.
   - Confirm ADR-022.
   - Budget alert + auto-shutdown test.
   - Build RG + VNet + subnets in the portal with the build log.
