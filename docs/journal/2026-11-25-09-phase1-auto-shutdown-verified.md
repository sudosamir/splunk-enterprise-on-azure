# 2026-11-25: Phase 1, Auto-shutdown verified, lab scripts run, Phase 1 done

- **Phase:** 1, closing (2026-11-25 11:37 to 2026-11-26 about 01:00 UTC+4, with a long pause; also a queue check at
  00:09 on the 25th)
- **Session goal:** read the Auto-shutdown result, run `lab-start` and `lab-stop` for real, close Phase 1. **Reached.**

## What we did
- **Auto-shutdown fired (ISS-017, ADR-027 passes), all times UTC+4:**
  - 00:31: notification email. 01:01:53: `deallocate` started, 01:02:07 succeeded.
  - The activity log's caller is an app ("Azure Lab Services"), not a user. That this app runs the DevTest Labs schedules is
    inferred.
  - Graceful: `hv_utils: Shutdown request received - graceful shutdown initiated`; systemd stopped everything in 2
    seconds; XFS mounted cleanly at the next boot. The open SSH session ended at 01:01:54 (Samir's `Broken pipe`).
- **First real `lab-start.sh`:** 88 s, all three checks passed, after Azure (not a script) had deallocated `gw-01`.
- **Outbound:** `curl -4 ifconfig.me` on `gw-01` matches `pip-gw-01` (compared without printing either).
- **First real `lab-stop.sh`:** 46 s, "0 lab VMs left running".
- **Docs:** ISS-017 closed; ADR-027, ADR-035, roadmap, build log, status, two notes and the scripts README updated; new
  runbook `lab-start-stop.md`. All `TODO (phase 1)` lines closed or moved to phase 2. README phase table was stale: fixed.
- **Phase 1 marked Done** (Samir's choice): every box is ticked and every "done when" criterion holds. The review of the
  Draft notes and diagrams moves to Phase 6 as a checkbox, due before the repo goes public.

## What I learned
- (Samir) Understood, no questions; no specifics given.

## Confusing / to revisit
- (Samir) Nothing.
- Open: why the two short-lead Auto-shutdown tests failed (best guess: a run closer than the 30-minute notification is
  skipped); two schedule writes on 2026-11-24 are unexplained (19:03 failed, 19:10 succeeded).

## Problems
- ISS-017 resolved (cause of the short tests not proven).
- Process, Claude's: `gw-01` was started at 11:44 for tests that take minutes and stayed on until 00:52, ≈ 13 h and
  ≈ $1.59. A run that starts a VM should end with the stop in the same run; the runbook now says so.
- Process, Claude's: a search command named the protected `secrets/` folder in a filter and was blocked by the deny rule.
  Rerun on the tracked folders only.

## Decisions
- No new ADR. Phase 1 marked Done with the review still open (Samir). NAT gateway SKU moved to phase 2 in ADR-023.

## Notes written or updated
- `docs/runbooks/lab-start-stop.md` (new)
- `notes/azure/cost-and-budgets.md`, `notes/azure/outbound-and-private-subnets.md` (Draft, updated)
- Reading list: no official pages opened.

## Lab state at end of session
- Running VMs: none (`gw-01` deallocated 00:52 UTC+4, 2026-11-26) · vCPU usage: 2 of 33 (deallocated VMs count) ·
  Anything billing: OS disk, `pip-gw-01`, DNS zone (fixed ≈ $5.35/month)

## Next steps
1. Phase 2 planning (docs only): standalone VM, NAT gateway SKU, ADR-034 mask at VM creation.
2. Splunk 10.6 system requirements and Linux install pages.
3. Runbook `add-a-vm.md` while building the first Splunk VM.
4. Samir: review the 9 Draft notes and preview the two diagrams (due before the repo goes public).
