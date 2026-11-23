# 2026-11-22: Phase 1 gw-01 decision pack

- **Phase:** 1, step 5 (`gw-01` decisions, before the build)
- **Session goal:** decide image, size, auto-shutdown, SNAT and DNS for `gw-01` and record them as Accepted ADRs,
  so the next session can go straight into the build.

## What we did
- **Start:** the lab check was clean (0 of 33 vCPUs, no VMs). Samir let Claude run the read-only research;
  Samir made every decision, picking the recommended option each time.
- **Image (ADR-025):**
  - Walked `list-publishers` → `list-offers` → `list-skus` → `show` per publisher. This is fast, unlike ISS-003's
    `--all`.
  - Three publishers have Rocky images: `resf`, `ciq`, and the legacy RESF publisher ID. All Rocky 9 candidates are
    Gen2 and NVMe-capable, and carry a Marketplace plan.
  - RESF vs CIQ: Microsoft endorses CIQ, but RESF is Rocky's own build. RESF's build files include `WALinuxAgent`
    and `cloud-init`.
  - Chose `resf:rockylinux-x86_64:9-base`. ADR-006 now clarifies that "official" means Rocky's own build.
- **Size (ADR-026, supersedes ADR-018):**
  - `az vm list-skus --all` showed every B-series v1 size as `NotAvailableForSubscription`, despite BS quota 10
    (ISS-012). Dsv3, the old fallback, is End of Life.
  - Samir: "choose the best size that fits this project… I don't want to face resource problems in the future."
  - Result: current generation only. `gw-01` D2s_v6, search heads D2s_v7. Management and HF get assigned in Phase 3,
    after a Dsv6/Dsv7 quota increase request.
  - Prices come from the Azure Retail Prices API.
- **Stopping VMs (ADR-027):** `scripts/lab-stop.sh` deallocates by tag. Per-VM Auto-shutdown is the safety net;
  whether it deallocates is tested on the first trigger.
- **SNAT (ADR-028):**
  - Tailscale SNAT stays on. `gw-01` advertises `10.10.0.0/16,168.63.129.16/32` with `--accept-dns=false`.
  - Revisit in Phase 3 for syslog source IPs.
- **DNS (ADR-029):** Private DNS zone `splunklab.internal` with autoregistration. Tailnet split DNS forwards it to
  168.63.129.16.
- **docs-verifier** checked the claims behind each ADR (sources are in the ADRs). Key facts:
  - Quota is not capacity.
  - MANA needs a Rocky 9.6+ kernel; without it, traffic uses the slower synthetic NIC.
  - The Auto-shutdown docs never say "deallocate".
  - Private DNS autoregistered records are removed while a VM is deallocated.
- **Bootstrap fallback** (in `network.md`): if the VM agent isn't *Ready*, redeploy `gw-01`. The serial console
  would need a password user.
- **Docs updated:**
  - `sizing.md`: role, quota and cost tables; B-series fallback removed.
  - `network.md`: SNAT, DNS and Tailscale flags.
  - `azure-environment.md`, roadmap Phase 1, README sizes.
  - Build log planned order: DNS zone is step 5, `gw-01` step 6, NAT gateway step 7.
- **Cost check (due today):**
  - Portal Cost analysis showed €13.18 month-to-date (budget €50). All of it came from two pre-lab resource groups
    deleted on 2026-11-21; `rg-splunklab-gwc` is €0.
  - `az group list` and `az resource list` show only free resources.
  - The CLI cost query returned no cost data at all (ISS-014).
- **Moved to next session:** Tailscale prep, so the whole build happens in one session.

## What I learned
- (Samir) "Learned image/size selection and deallocate vs stop."

## Confusing / to revisit
- (Samir) "Nothing shaky."
- Open Check: Cost analysis forecasts €21.50 for November while nothing bills. Why? Answer at the next session start.

## Problems
- ISS-012: B-series v1 `NotAvailableForSubscription` despite BS quota 10. The plan changed (ADR-026).
- ISS-013: JMESPath has no `to_lower()` in `--query`. Claude wrote that query.
- ISS-014: `az consumption usage list` returns no cost data. Workaround: the portal.

## Decisions
- ADR-025: Rocky Linux 9 image `resf` 9-base, Gen2 (**Accepted**)
- ADR-026: VM sizes, current generation only (**Accepted**). Supersedes ADR-018.
- ADR-027: deallocate script plus Auto-shutdown safety net (**Accepted**)
- ADR-028: Tailscale keeps SNAT on, revisit in Phase 3 (**Accepted**)
- ADR-029: Private DNS zone `splunklab.internal` with autoregistration (**Accepted**)

## Notes written or updated
- `notes/azure/vm-images-and-sizes.md` (new, Draft)
- `notes/azure/cost-and-budgets.md` (updated: stop vs deallocate table, ISS-014)

## Addendum: Claude Code permissions (after the session-end commit)
- Samir asked that read-only commands and fetches from official docs no longer need permission.
- What drove it:
  - ~25 one-off "don't ask again" entries had piled up in `settings.local.json`.
  - One of them, `Bash(az vm *)`, let `az vm open-port` and `auto-shutdown` through without asking.
- claude-code-guide verified the permission docs.
- Samir chose: curated read-only tools plus `python3`/`awk`/`sed`; official domains with their subdomains; clean up
  the local file. This became **ADR-030**, and the rules files were updated.
- Residual risk accepted: scripts can read files without naming them. The sandbox (Phase 6) is the hard boundary.
- An automated security review of that commit found several issues:
  - interpreters plus auto-allowed fetches give a prompt-injection path to arbitrary code and exfiltration
  - `*.azure.com` includes customer-controlled hosts (`cloudapp.azure.com`)
  - exec/write flags in `rg` (`--pre`) and `sort` (`-o`, `--compress-program`)
- Samir chose to make interpreters prompt again. That became **ADR-031** (supersedes ADR-030): `prices.azure.com`
  only, plus denies for those flags.
- A second review showed that the `sort` denies could be bypassed (abbreviated long options, bundled short options).
  So `sort` and `rg` were removed from allow, and their denies dropped (the ISS-009 lesson; ADR-031 "Corrected" note).

## Addendum: reading list (2026-11-23)
- Samir asked whether the doc links from session start get recorded. Only partly: pages cited in ADRs, notes or docs
  were kept; pages only read were lost (the journal had no links).
- Options: a journal section, a central reading list, or no change. Samir chose **a central reading list**.
- Added `docs/reading-list.md`, seeded with all 103 doc pages already cited in the repo (by topic, with where each is
  cited and when it was last checked). `/session-end` now has a reading-list step (step 6).

## Lab state at end of session
- Running VMs: none · vCPU usage: 0 of 33 · Anything billing: nothing. The November total, €13.18, came from
  deleted pre-lab resources.

## Next steps
1. Tailscale prep, docs first: `tag:subnet-router` with `tagOwners` in the tailnet policy. Generate the auth key
   only at build time.
2. Build log step 5: Private DNS zone `splunklab.internal` and its VNet link with autoregistration (~$0.50/month).
3. Build log step 6: `pip-gw-01` and `gw-01` (D2s_v6, resf 9-base, static 10.10.5.10, NIC NSG None, Auto-shutdown).
   Then first-boot checks, the Run Command bootstrap, and tests.
4. Optional, 2026-11-23: the November total should still be about €13.18.
