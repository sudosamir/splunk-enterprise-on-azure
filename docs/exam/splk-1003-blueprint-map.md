# SPLK-1003 blueprint map

**Exam:** Splunk Enterprise Certified Admin (exam code SPLK-1003): 56 questions, 60 minutes (includes 3 minutes for
the exam agreement), professional level. Prerequisite: Splunk Core Certified Power User (SPLK-1002), done.

**Sources** (sections and weights checked against the PDF by Samir on 2026-11-20 and again on 2026-11-21).
Re-check before booking, because blueprints get revised:
- Blueprint PDF: <https://www.splunk.com/en_us/pdfs/training/splunk-test-blueprint-enterprise-admin.pdf>
- Exam page: <https://www.splunk.com/en_us/training/certification-track/splunk-enterprise-certified-admin.html>
  (the page itself doesn't show the code "SPLK-1003")

> **Not in this blueprint:** indexer clustering and search head clustering (SPLK-2002 Architect topics).
> We still build them in Phases 4–5 because they matter for real work.

The "Notes" column links the lookup card(s) once they exist. Tick "Covered" when the hands-on part is done
and the note is reviewed. Tick "Exam-ready" after practice questions on that section feel easy.

| # | Section | Weight | Phase(s) | Notes | Covered | Exam-ready |
|---|---|---|---|---|---|---|
| 1 | Splunk Admin Basics | 5% | 2 | [`install-and-first-start.md`](../../notes/splunk/install-and-first-start.md) (install part, Draft); TODO (phase 2): components, CLI and Web basics | [ ] | [ ] |
| 2 | License Management | 5% | 2, 3 | TODO (phase 2): `notes/splunk/licensing.md` | [ ] | [ ] |
| 3 | Splunk Configuration Files | 5% | 2 | [`config-files-precedence.md`](../../notes/splunk/config-files-precedence.md) (Reviewed) | [x] | [ ] |
| 4 | Splunk Indexes | 10% | 2 (4) | TODO (phase 2): `notes/splunk/indexes.md` | [ ] | [ ] |
| 5 | Splunk User Management | 5% | 2 | TODO (phase 2): `notes/splunk/users-roles-auth.md` | [ ] | [ ] |
| 6 | Splunk Authentication Management | 5% | 2, 3 | TODO (phase 2): `notes/splunk/users-roles-auth.md` | [ ] | [ ] |
| 7 | Getting Data In | 5% | 2 | TODO (phase 2) | [ ] | [ ] |
| 8 | Distributed Search | 10% | 3 | TODO (phase 3): `notes/splunk/distributed-search.md` | [ ] | [ ] |
| 9 | Getting Data In – Staging | 5% | 2, 3 | TODO (phase 2) | [ ] | [ ] |
| 10 | Configuring Forwarders | 5% | 2, 3 | TODO (phase 2): `notes/splunk/forwarders.md` | [ ] | [ ] |
| 11 | Forwarder Management | 10% | 3 | TODO (phase 3): `notes/splunk/deployment-server.md` | [ ] | [ ] |
| 12 | Monitor Inputs | 5% | 2 | TODO (phase 2) | [ ] | [ ] |
| 13 | Network and Scripted Inputs | 5% | 2, 3 | TODO (phase 2) | [ ] | [ ] |
| 14 | Agentless Inputs | 5% | 2, 3 | TODO (phase 2) | [ ] | [ ] |
| 15 | Fine Tuning Inputs | 5% | 2, 3 | TODO (phase 2) | [ ] | [ ] |
| 16 | Parsing Phase and Data | 5% | 2, 3 | TODO (phase 2): `notes/splunk/props-transforms.md` | [ ] | [ ] |
| 17 | Manipulating Raw Data | 5% | 2, 3 | TODO (phase 2): `notes/splunk/props-transforms.md` | [ ] | [ ] |
| | **Total** | **100%** | | | | |

## Weight by phase (where most learning happens)
- **Phase 2 (standalone):** sections 1–7, 9, 10, 12–17 at single-instance level, the bulk of the exam.
- **Phase 3 (distributed):** sections 8 (10%) and 11 (10%), plus the distributed side of 2, 6, 9, 10, 13–17.
- **Phases 4–6:** beyond the blueprint (SPLK-2002 prep, real-world operations).

## Exam-prep reminders
- The course and many practice questions show **9.x UI and terminology**. Where 10.6 differs, note it in the
  topic's note under "Gotchas".
- **10.x renamed the deployment server to "agent management"** (its clients are now "agents"). The blueprint
  and the course still say *deployment server* / *forwarder management*; expect both terms.
- Current docs say *cluster manager*, *license manager* and *peer* where older docs said *master* and *slave*.
  Older material and some config settings (e.g. `master_uri`, now `manager_uri`) still show the old names.
