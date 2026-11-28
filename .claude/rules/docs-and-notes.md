---
paths:
  - "docs/**"
  - "notes/**"
---

# Docs & notes conventions

## Which file holds what (one home per fact)
| File | Rule |
|---|---|
| `docs/status.md` | **Replace** content each session (keep it short: it is imported into every session). No history. |
| `docs/journal/YYYY-MM-DD-NN-phaseN-<topic>.md` | One per session, from `docs/templates/journal-entry.md`. NN = session number (highest + 1). History lives here. Screenshots: `screenshots/<same name>/` (ADR-033). |
| `docs/prep/phase-N/NN-<topic>.md` | One pre-read per session (ADR-049), from `docs/templates/session-prep.md`. Written at `/session-end` for the next session; updated at `/session-start` if the plan changes. About one screen: plan, short theory, words to know, 2–3 checked doc links. Add its row to `docs/prep/README.md`. |
| `docs/decisions.md` | Append ADRs from `docs/templates/adr.md`. Sequential IDs (`ADR-0XX`), never renumber. Update the index table. To change a decision, write a new ADR and mark the old one `Superseded by ADR-0XX`. |
| `docs/issues.md` | Append from `docs/templates/issue.md`. Sequential IDs (`ISS-0XX`). Update the index table. Exact error text, redacted. |
| `docs/roadmap.md` | Tick checkboxes; add items when scope changes (record why in the journal). |
| `docs/exam/splk-1003-blueprint-map.md` | Link notes, tick Covered / Exam-ready. |
| `notes/<area>/<topic>.md` | Lookup cards from `docs/templates/note.md`; always add or refresh the row in `notes/README.md`. |
| `docs/reading-list.md` | Index of every official page we opened, by topic: link, why, cited in, last checked. Updated at `/session-end`. ADRs and notes still cite their own sources. |

## Style
- English, concise, scannable: tables, bullets, short code blocks with the **host and file path** in a comment.
- Placeholders that aren't done yet: `TODO (phase N): ...`. Never leave a bare TODO.
- Cite official sources with URLs (help.splunk.com for 10.x, learn.microsoft.com). Add "verified on <version>, <date>".
  If a URL was not opened and checked, mark it `(URL to verify)`.
- Facts provided by Samir but not verified by Claude are labeled as such (e.g. "verified by Samir 2026-11-20").
- Notes are drafted by Claude and **reviewed by Samir**: set `Status: Draft` until Samir confirms, then `Reviewed`.
- Relative links between docs; keep anchors stable (ADR/ISS headings are linked from elsewhere: don't rename them).
- Public-safe: see `.claude/rules/security-and-secrets.md`.
