---
name: write-note
description: Create or update a lookup note (lookup card) in notes/<area>/<topic>.md from the note template and link it in notes/README.md. Use after covering a topic hands-on, or when Samir asks to note something down.
argument-hint: "[area/topic, e.g. splunk/indexes]"
---

# Write or update a lookup note

Target (may be empty): $ARGUMENTS

## Steps
1. Read `docs/templates/note.md` and `notes/README.md`.
2. Pick the file: `notes/<area>/<topic>.md` with area = `splunk` | `azure` | `linux`, topic in kebab-case
   (e.g. `config-files-precedence`, `indexes`, `forwarders`, `deployment-server`, `props-transforms`,
   `distributed-search`, `licensing`, `users-roles-auth`, `monitoring-console`, `troubleshooting`). If a note on
   the topic exists, **update it** instead of creating a duplicate.
3. Draft as a **lookup card**:
   - what / why in a few lines
   - "How" with real commands and config snippets, each with host + file path
   - gotchas: 9.x vs 10.6 differences, precedence traps
   - verify/troubleshoot (`btool`, logs, searches)
   - official doc URLs
   - "Verified on Splunk 10.6 / date"
   - related notes/ADRs and the SPLK-1003 section
   Prefer what we actually ran in the lab over generic examples.
4. Set `Status: Draft`. Show it to Samir; Samir reviews and edits. Set `Reviewed` only when Samir confirms.
5. Add or refresh the row in `notes/README.md` (topic, file link, blueprint section, status, last verified).
6. If the note maps to a blueprint section, link it in `docs/exam/splk-1003-blueprint-map.md`.

## Rules
- Concise: if it reads like an essay, cut it. Aim for a page or two at most.
- Public-safe: placeholders for secrets, no IDs or public IPs.
