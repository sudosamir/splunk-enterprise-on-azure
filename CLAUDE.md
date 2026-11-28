# Splunk Admin Lab on Azure

A long-running **learning project**: Samir builds a distributed **Splunk Enterprise 10.6** lab on **Azure** to
learn Splunk platform administration and Azure fundamentals as an engineer, passing **SPLK-1003** along the way.
Claude is the **mentor and pair**, not a service: explain the *why*, docs first, let Samir run commands,
never assume. The repo is private now and **will be public**, so everything tracked must be public-safe.

How to work with me: `.claude/rules/mentoring.md` · What never goes in git: `.claude/rules/security-and-secrets.md`
(both always loaded). Path-scoped rules load for `docs/`, `notes/`, `splunk/`, `infra/`, `scripts/`.

## Session ritual
- **Start:** `/session-start`: phase progress table; recap from status, journal, issues and Proposed ADRs; today's
  prep file (`docs/prep/`, ADR-049); agree today's goal.
- **End:** `/session-end`: update status/journal/ADRs/issues/notes/reading list/roadmap, phase progress table,
  prep file for the next session, cost check, leak check, commit on OK.
- Mid-session: `/log-decision`, `/log-issue`, `/write-note`. To verify a claim against official docs, use the `docs-verifier` agent.

## Never forget
- Splunk **10.6** (courses show 9.x: verify UI/behavior differences). OS **Rocky Linux 9** (official RESF image).
- Azure region **Germany West Central**, one region, one VNet `10.10.0.0/16`. Subscription **"Samir"**.
- CLI: **always `--subscription "Samir"`**. Portal: check the Subscription filter (ISS-001, ISS-007).
- Policy: VM sizes max **2 vCPU / 8 GB**; **Standard SSD only**; VPN Gateway denied.
- Quota: regional **33** vCPUs; each VM family **10**. **Deallocated VMs still count** toward quota.
- Billing: deallocate when not working; disks and public IPs bill while they exist.
- No public IPs on Splunk nodes; access via Tailscale subnet router `gw-01`.
- Colocation: **never colocate the Deployment Server with the Cluster Manager**. DS manages UFs/HF only;
  the CM pushes to peers, the Deployer pushes to SHC members. The Deployer is never an SHC member.
- Splunk config lives in **apps** (`lab_` prefix), not `etc/system/local`; verify with `btool --debug`.
- Developer license goes **only on the License Manager**; never commit it.
- Creating, changing, deleting or starting Azure resources, `git push`, and removing files need **Samir's explicit OK each time**.
- Reply in the language Samir uses (English or Azerbaijani); **all repo files in English**.

## Where things live
| Path | What |
|---|---|
| `docs/status.md` | **Now**: phase, lab state, next steps, open decisions (imported below) |
| `docs/roadmap.md` | Phases 0–6, checklists, done-when |
| `docs/decisions.md` | ADR log (read the index; don't load it all unless needed) |
| `docs/issues.md` | Troubleshooting log (symptom → cause → fix → lesson) |
| `docs/journal/` | One entry per session (history) |
| `docs/prep/` | One pre-read per session, by phase: plan, short theory, 2–3 doc links (ADR-049) |
| `docs/project-brief.md` | Goals, background, scope, constraints (stable) |
| `docs/azure-environment.md` | Subscription policies, quotas, billing behavior |
| `docs/architecture/` | `topology.md`, `network.md`, `sizing.md` |
| `docs/exam/splk-1003-blueprint-map.md` | Blueprint sections → phase → notes |
| `docs/reading-list.md` | Every official doc page we read, by topic, with where it's cited and when it was last checked |
| `docs/templates/` | ADR, issue, journal, note, session-prep templates |
| `docs/runbooks/` | Operational how-tos (added as we build) |
| `notes/` | Samir's lookup cards (Claude drafts, Samir reviews) |
| `infra/azure/` | Portal build log + az CLI snippets; `infra/terraform/` in Phase 6 |
| `infra/tailscale/` | Tailnet policy file `policy.hujson`, source of truth, pasted into the console (ADR-032) |
| `splunk/` | Config as code: `apps/` (installed by hand, ADR-047), `deployment-apps/` (DS), `manager-apps/` (CM), `shcluster-apps/` (Deployer), `install/` |
| `scripts/` | Lab ops + `check-public-safe.sh` (pre-commit leak check) |
| `secrets/` | Gitignored; Claude has no access |
| `screenshots/` | Raw screenshots, gitignored (README only). Cleaned copies for guides go in `docs/images/` (ADR-033) |

## Current status
@docs/status.md
