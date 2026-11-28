---
name: session-end
description: End a working session on the Splunk Azure lab. Updates status, journal, ADRs, issues, notes, reading list and roadmap, checks for running VMs, runs the public-safe check, then proposes a commit and asks before pushing.
disable-model-invocation: true
---

# Session end

Goal: leave the repo so that the next session (with or without Claude) can resume from it alone.

## Steps
1. **Ask Samir** (wait for answers):
   - What did you learn today, in your own words?
   - What was confusing or still feels shaky?
   - Anything to add to notes or the "to revisit" list?
2. **Update `docs/status.md`**: replace its content, don't append history. Keep it short:
   - phase and step
   - lab state
   - done recently (this session only)
   - next steps, blockers, open decisions
   - quota & cost snapshot
   Update "Last updated".
3. **Write the journal entry** `docs/journal/YYYY-MM-DD-NN-phaseN-<topic>.md` from `docs/templates/journal-entry.md`,
   including Samir's answers from step 1. NN = the highest existing session number + 1; phaseN = the phase worked in.
4. **Screenshots** (ADR-033): save the images Samir pasted this session, then rename them `NN-<topic>-<what>.png`:
   `scripts/extract-session-screenshots.sh screenshots/<journal file name without .md>/ <transcript>`
   (transcript: `~/.claude/projects/<project>/<session-id>.jsonl`; the session ID is the folder above `scratchpad` in
   your scratchpad path). Naming rules: `screenshots/README.md`.
5. **ADRs / issues:** for every decision made or problem fixed this session that isn't logged yet, append it using
   `docs/templates/adr.md` / `docs/templates/issue.md` with the next sequential ID, and update the index tables.
6. **Notes:** draft or update lookup cards for topics covered (`docs/templates/note.md`, `Status: Draft`), and
   update `notes/README.md`.
7. **Reading list:** add a row to `docs/reading-list.md` for every official page opened this session, including the
   session-start "start here" page and pages that were not cited. For pages already listed, update **Checked** and
   **Cited in**.
8. **Tick checkboxes** in `docs/roadmap.md` and `docs/exam/splk-1003-blueprint-map.md` for what is actually done.
9. **Phase progress table:** show Samir the current phase's table, updated with today's work (same format as
   `.claude/skills/session-start/SKILL.md` step 2). An item touched but not finished is `🔶 partly`, not `✅`.
   Update the **lab map** (`docs/architecture/lab-map.md`, one Mermaid diagram: built / next / later; create it on the
   first run). If a topic was covered, offer **5 exam-style questions** (mentoring rule "Session shape").
10. **Prep file for the next session** (ADR-049): agree the next session's topic with Samir (from status.md "Next
   steps"), then write `docs/prep/phase-N/NN-<topic>.md` from `docs/templates/session-prep.md` (NN = this session's
   number + 1) and add its row to `docs/prep/README.md`. Keep it to about one screen. Doc links: 2–3 pages that were
   opened and checked; otherwise mark them `(URL to verify)`.
11. **Cost check:** offer to run
   `az vm list -d --subscription "Samir" --query "[?powerState!='VM deallocated'].{name:name, state:powerState}" -o table`.
   If anything is running, remind Samir to deallocate (and offer the command; it needs an explicit OK).
12. **Leak check:** run `scripts/check-public-safe.sh --all`. Fix any hit before continuing.
13. **Show the diff** (`git status`, `git diff --stat`, then the relevant parts) and propose a commit message:
   `type(scope): summary` (types: `docs`, `chore`, `infra`, `splunk`, `scripts`, `fix`). Example: `docs(phase1): log NSG design and outbound ADR`.
14. **Commit only after Samir's OK.** Then **ask before** `git push`.

## Rules
- Never write secrets, IDs or public IPs (see `.claude/rules/security-and-secrets.md`).
- If the session was short, steps 3–8 can be minimal, but status.md, the journal, the phase progress table and the
  next prep file are always done.
