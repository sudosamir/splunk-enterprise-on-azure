---
name: session-start
description: Start a working session on the Splunk Azure lab. Reads status, the latest journal entry, open issues and Proposed ADRs, gives a short recap, and proposes today's goal. Use when Samir begins a session or asks "where were we?".
---

# Session start

Goal: get both of us back into context in under a minute, then agree on one goal for the session.

## Steps
1. Read, in this order (read-only):
   - `docs/status.md` (already imported via CLAUDE.md, but re-read it for freshness)
   - the most recent file in `docs/journal/` (sort by file name; names start with `YYYY-MM-DD-NN`, NN = session number)
   - `docs/issues.md`: only the index table; note rows whose Status is `Open` or `Workaround`
   - `docs/decisions.md`: only the index table; note rows whose Status is `Proposed`
   - the current phase's section in `docs/roadmap.md` (all items, ticked and unticked, and "Done when")
   - this session's prep file (ADR-049): `docs/prep/phase-N/NN-*.md`, NN = the highest journal session number + 1
2. Show the **phase progress table** for the current phase (Samir's request, 2026-11-28; `/session-end` shows the
   same table). One row per roadmap item of the phase:
   | # | Item (short) | Status |
   |---|---|---|
   Status: `✅ done (session NN)`, `🔶 partly: <what's left>`, `⬜`; mark the items planned for this session **next**.
   Below the table: the phase's "Done when" lines, each with its state.
3. Give Samir a **5–10 line recap**:
   - where we are (phase, step) and what was done last time
   - lab state as last recorded (running VMs, vCPU usage, anything billing)
   - open questions / Proposed ADRs that block the next step
   - the next 1–3 roadmap items
4. **Today's goal:**
   - If a prep file exists: link it, summarize its goal and plan in 2–3 lines, and ask Samir to confirm or change
     it. If the goal changes, update the prep file (plan, theory, links; set **Updated**) before starting.
   - If none exists: propose one goal (a concrete milestone, not a time box) plus the official doc page we start
     from; once Samir agrees, write the prep file from `docs/templates/session-prep.md`, add its row to
     `docs/prep/README.md`, and give Samir a moment to read it before the first hands-on step.
5. **Warm-up** (mentoring rule "Session shape", 5 min): 3 recall questions on the last session's topic; if a Draft
   note exists, 3 questions from one of them (answered → `Status: Reviewed`). Skip if Samir wants to start right away.
6. Offer (don't run unasked) a **read-only lab check**:
   ```bash
   az account show --subscription "Samir" --query name -o tsv
   az vm list -d --subscription "Samir" -o table
   az vm list-usage --location germanywestcentral --subscription "Samir" -o table
   ```
   If VMs are running that status.md says should be deallocated, point it out (cost).
   Never paste subscription IDs or public IPs from the output into any file.

## Rules
- Do not modify any file in this skill.
- If status.md and the journal disagree, say so and ask which is right.
- Reply in the language Samir used to start the session.
