---
name: session-end
description: End a working session on the Splunk Azure lab. Updates status, journal, ADRs, issues, notes and roadmap, checks for running VMs, runs the public-safe check, then proposes a commit and asks before pushing.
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
3. **Write the journal entry** `docs/journal/YYYY-MM-DD-<topic>.md` from `docs/templates/journal-entry.md`,
   including Samir's answers from step 1.
4. **ADRs / issues:** for every decision made or problem fixed this session that isn't logged yet, append it using
   `docs/templates/adr.md` / `docs/templates/issue.md` with the next sequential ID, and update the index tables.
5. **Notes:** draft or update lookup cards for topics covered (`docs/templates/note.md`, `Status: Draft`), and
   update `notes/README.md`.
6. **Tick checkboxes** in `docs/roadmap.md` and `docs/exam/splk-1003-blueprint-map.md` for what is actually done.
7. **Cost check:** offer to run
   `az vm list -d --subscription "Samir" --query "[?powerState!='VM deallocated'].{name:name, state:powerState}" -o table`.
   If anything is running, remind Samir to deallocate (and offer the command; it needs an explicit OK).
8. **Leak check:** run `scripts/check-public-safe.sh --all`. Fix any hit before continuing.
9. **Show the diff** (`git status`, `git diff --stat`, then the relevant parts) and propose a commit message:
   `type(scope): summary` (types: `docs`, `chore`, `infra`, `splunk`, `scripts`, `fix`). Example: `docs(phase1): log NSG design and outbound ADR`.
10. **Commit only after Samir's OK.** Then **ask before** `git push`.

## Rules
- Never write secrets, IDs or public IPs (see `.claude/rules/security-and-secrets.md`).
- If the session was short, steps 3–6 can be minimal, but status.md and the journal are always updated.
