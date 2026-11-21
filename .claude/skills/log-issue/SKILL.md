---
name: log-issue
description: Record a problem we hit (symptom, root cause, fix, lesson) as the next sequential ISS entry in docs/issues.md using the issue template, and update the index table. Use after troubleshooting something, even a small gotcha.
argument-hint: "[short symptom title]"
---

# Log an issue

Issue title (may be empty): $ARGUMENTS

## Steps
1. Read `docs/templates/issue.md` and the index table at the top of `docs/issues.md`.
2. Next ID = highest existing `ISS-0XX` + 1 (zero-padded to 3 digits). Never reuse or renumber.
3. Fill every field:
   - **exact** error text (redacted)
   - environment/versions
   - root cause (if not certain, say "suspected" and why)
   - exact fix commands/settings
   - how we verified it
   - a one-line lesson
   - sources
4. Show the draft and ask for OK. Then append at the end of `docs/issues.md` and add the index row
   (ID linked to its heading anchor, date, phase, component, title, status).
5. If the lesson is a reusable fact, offer to add it to the relevant note (`/write-note`).

## Rules
- Heading format exactly: `## ISS-0XX: <Title>`.
- Redact before saving: subscription/tenant IDs → `<subscription-id>`, public IPs → `<public-ip>`, secrets → `<redacted>`.
