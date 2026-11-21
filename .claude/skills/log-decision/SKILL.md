---
name: log-decision
description: Record an architecture/design decision as the next sequential ADR in docs/decisions.md using the ADR template, and update the index table. Use when Samir and Claude settle a choice between options.
argument-hint: "[short decision title]"
---

# Log a decision (ADR)

Decision title (may be empty): $ARGUMENTS

## Steps
1. Read `docs/templates/adr.md` and the index table at the top of `docs/decisions.md`.
2. Next ID = highest existing `ADR-0XX` + 1 (zero-padded to 3 digits). Never reuse or renumber.
3. Draft the ADR with Samir:
   - context (facts, versions, limits)
   - at least two options with pros/cons
   - decision, consequences
   - **sources with URLs** (verify with the `docs-verifier` agent if not already verified; otherwise mark `(URL to verify)`)
   - related ADRs/issues
   Status is `Proposed` unless Samir confirms `Accepted`.
4. Show the draft and ask for OK. Then append it at the end of `docs/decisions.md` and add a row to the index table
   (ID, title linked to its heading anchor, date, status, phase).
5. If it supersedes an earlier ADR, set the old one's status to `Superseded by ADR-0XX` (in both the entry and the index).
6. If the decision resolves an item in `docs/status.md` → "Open decisions", remove it there.

## Rules
- Heading format exactly: `## ADR-0XX: <Title>` (anchors are linked from other docs; don't rename later).
- Public-safe: no IDs, public IPs or secrets.
