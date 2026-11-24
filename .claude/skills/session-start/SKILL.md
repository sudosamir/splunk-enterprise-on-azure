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
   - the current phase's section in `docs/roadmap.md` (first unticked checkboxes)
2. Give Samir a **5–10 line recap**:
   - where we are (phase, step) and what was done last time
   - lab state as last recorded (running VMs, vCPU usage, anything billing)
   - open questions / Proposed ADRs that block the next step
   - the next 1–3 roadmap items
3. **Propose one goal for today** (a concrete milestone, not a time box) plus which official doc page we start
   from. Ask Samir to confirm or change it.
4. Offer (don't run unasked) a **read-only lab check**:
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
