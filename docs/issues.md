# Issues & troubleshooting log

Problems we hit, why they happened, how we fixed them, and what to remember. New entries use
[`docs/templates/issue.md`](templates/issue.md) (or `/log-issue`). IDs are sequential and never renumbered.

| ID | Date | Phase | Component | Title | Status |
|---|---|---|---|---|---|
| [ISS-001](#iss-001-quota-page-showed-another-students-subscription) | 2026-11-20/21 | 0 | Azure portal | Quota page showed another student's subscription | Resolved |
| [ISS-002](#iss-002-az-policy-assignment-list---disable-scope-strict-search-unrecognized) | 2026-11-20/21 | 0 | az CLI | `--disable-scope-strict-search` unrecognized | Workaround |
| [ISS-003](#iss-003-az-vm-image-list---all-hung-for-10-minutes) | 2026-11-20/21 | 0 | az CLI | `az vm image list --all` hung 10+ minutes | Workaround |
| [ISS-004](#iss-004-6-of-10-vcpus-used-with-no-running-vms) | 2026-11-20/21 | 0 | Azure quota | 6 of 10 vCPUs "used" with no running VMs | Resolved |
| [ISS-005](#iss-005-new-quota-request-button-greyed-out) | 2026-11-20/21 | 0 | Azure portal | "New Quota Request" button greyed out | Resolved |
| [ISS-006](#iss-006-az-vm-delete---ids-expected-at-least-one-argument) | 2026-11-20/21 | 0 | az CLI | `az vm delete --ids` expected at least one argument | Not a bug |
| [ISS-007](#iss-007-portal-still-showed-vmsrgs-after-cleanup) | 2026-11-20/21 | 0 | Azure portal | Portal still showed VMs/RGs after cleanup | Resolved |
| [ISS-008](#iss-008-claude-code-allow-rules-let-bash-read-secrets-and-write-files) | 2026-11-21 | 0 | Claude Code permissions | Allow rules let Bash read secrets and write files | Superseded by ISS-009 |
| [ISS-009](#iss-009-denylist-patches-were-still-bypassable) | 2026-11-21 | 0 | Claude Code permissions | Denylist patches were still bypassable | Resolved |
| [ISS-010](#iss-010-tag-key-saved-with-a-trailing-space) | 2026-11-21 | 1 | Azure portal (Tags) | Tag key saved with a trailing space (`"owner "`) | Resolved |
| [ISS-011](#iss-011-leak-check-flagged-prose-as-a-secret-assignment) | 2026-11-21 | 1 | Leak check | Prose flagged as a secret assignment | Resolved |

> Dates: these seven came up during the 2026-11-20/21 planning sessions; exact day per issue was not recorded.

---

## ISS-001: Quota page showed another student's subscription

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** Azure portal (Quotas) · **Status:** Resolved

### Symptom
The quota CSV export and the quota request form showed another student's subscription, and the portal said:
```
You don't have permissions to adjust quotas. You must be assigned the Contributor role or higher
```

### Environment
Azure portal, account with access to several academy subscriptions.

### Root cause
The portal's **Subscription filter defaulted to another subscription** the account can see (where it has no
Contributor rights), not to "Samir" (where it is Owner).

### Fix
Set the Subscription filter on the Quotas page to **Samir**, then repeat the export / request.

### Verification
The quota rows then showed the "Samir" subscription and the request form was editable.

### Lesson
Always check the Subscription filter in the portal. In the CLI, always pass `--subscription "Samir"` explicitly.

---

## ISS-002: `az policy assignment list --disable-scope-strict-search` unrecognized

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** az CLI · **Status:** Workaround

### Symptom
```
az policy assignment list --disable-scope-strict-search
ERROR: unrecognized arguments: --disable-scope-strict-search
```

### Environment
az CLI in WSL Ubuntu (2.86.0 at the time of writing).

### Root cause
The flag (seen in older examples) is not accepted by the installed az CLI version. Flags change between
az CLI releases.

### Fix
Used **Portal › Policy › Assignments** instead. Inherited management-group assignments are visible there,
with their scope.

### Verification
All assignments affecting the subscription were listed (recorded in [`azure-environment.md`](azure-environment.md)).

### Lesson
Verify flags against the installed version with `az <group> <command> --help` before trusting examples.
TODO (phase 1): find the az CLI way to list inherited assignments (e.g. via `--scope` on the subscription)
and record it in a note.

---

## ISS-003: `az vm image list --all` hung for 10+ minutes

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** az CLI · **Status:** Workaround

### Symptom
```
az vm image list --offer rocky --location germanywestcentral --all
```
ran for more than 10 minutes without returning.

### Root cause
`--all` queries the whole Marketplace image catalog live instead of the cached popular-images list.
That is very slow. `--offer` is only a substring filter applied over that large result.

### Fix
Use the portal Marketplace search (search "Rocky Linux", pick the official image from the Rocky Enterprise
Software Foundation), or narrow the CLI query with `--publisher` (and `--offer`/`--sku`), e.g. walking
`az vm image list-publishers` → `list-offers` → `list-skus` for one location.

### Lesson
Avoid `--all` on Marketplace image listing; narrow by publisher first.
TODO (phase 1): record the exact publisher/offer/SKU URN of the official Rocky 9 image (Gen2) in
[`infra/azure/portal-build-log.md`](../infra/azure/portal-build-log.md).

---

## ISS-004: 6 of 10 vCPUs "used" with no running VMs

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** Azure quota · **Status:** Resolved

### Symptom
Quota usage showed 6 of 10 regional vCPUs in use although no VM was running.

### Root cause
Three **deallocated** D2s_v3 VMs from earlier work still existed. vCPU quota counts **existing** VMs
(running or stopped/deallocated), not running ones.

### Fix
Deleted the old resource groups (with OK from the subscription admin). Usage went to 0 of 33 after the quota increase.

### Verification
```bash
az vm list-usage --location germanywestcentral --subscription "Samir" -o table
```

### Lesson
Deallocating saves compute cost but does **not** free quota. Plan the phase quota budget by VMs that exist
(see [`architecture/sizing.md`](architecture/sizing.md)).

### Sources
- See ADR-004 sources (Azure vCPU quotas).

---

## ISS-005: "New Quota Request" button greyed out

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** Azure portal (Quotas) · **Status:** Resolved

### Symptom
On the Quotas page the **New Quota Request** button was disabled.

### Root cause
No quota row was selected. The button only acts on selected rows.

### Fix
Tick the checkbox of the quota row (e.g. *Total Regional vCPUs*), or use the row's pencil (edit) icon.

### Lesson
In the portal, a greyed-out action often means "select something first".

---

## ISS-006: `az vm delete --ids` expected at least one argument

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** az CLI · **Status:** Not a bug

### Symptom
```
az vm delete --ids $(az vm list ... -o tsv) --yes
ERROR: argument --ids: expected at least one argument
```

### Root cause
The inner `az vm list` returned nothing: deleting the resource groups had already removed the VMs,
so `--ids` received an empty list.

### Fix
None needed. Deleting a resource group deletes every resource inside it.

### Lesson
When a command substitution feeds a destructive command, run the inner command alone first and look at
its output. Prefer deleting by resource group when everything shares one lifecycle (ADR-022: one RG for the lab).

---

## ISS-007: Portal still showed VMs/RGs after cleanup

- **Date:** 2026-11-20/21 · **Phase:** 0 · **Component:** Azure portal · **Status:** Resolved

### Symptom
After cleanup, the portal's VM and resource group lists still showed VMs and resource groups.

### Root cause
The list filter was **"Subscription equals all"**, so other students' subscriptions were included.

### Fix
Filter to **Samir**. Confirm with the CLI, which is the reliable check:
```bash
az group list --subscription "Samir" -o table
az vm list -d --subscription "Samir" -o table
```

### Lesson
Same root cause family as ISS-001: subscription scope. Trust `--subscription "Samir"` in the CLI over
default portal views.

---

## ISS-008: Claude Code allow rules let Bash read secrets and write files

- **Date:** 2026-11-21 · **Phase:** 0 · **Component:** Claude Code permissions (`.claude/settings.json`) · **Status:** Superseded by ISS-009 (this fix was incomplete)

### Symptom
An automated security review of the first commit flagged two problems:
1. Auto-allowed "read-only" commands could print secrets without a prompt, despite the `Read()` deny rules.
   Examples: `grep -r <x> secrets/`, `jq . <file>`, `git diff --no-index secrets/<file> /dev/null`.
2. `git diff/log/show` are not purely read-only: `--output=<file>` writes files and `--ext-diff` can run an external program.

### Environment
Claude Code 2.1.x, project `.claude/settings.json` from the Phase 0 scaffold.

### Root cause
- Per the Claude Code docs, `Read()` deny rules apply to Claude's file tools and to Bash `cat/head/tail/sed/tee`.
  They do **not** apply to `grep -r`, other programs, or scripts that open files themselves.
- An allow rule like `Bash(git diff *)` allows *every* option of that command.
- Some secret locations were missing from the deny list: the gh token in `~/.config/gh/`, `~/.git-credentials`,
  `~/.claude/.credentials.json`, and the token printers `gh auth token` / `az account get-access-token`.

### Fix
In `.claude/settings.json`:
- removed `Bash(grep *)` from allow (Claude's Grep tool honors `Read()` denies)
- added Bash denies for any command mentioning secret paths: `Bash(*secrets/*)`, `Bash(*.ssh/*)`, `Bash(*.azure/*)`,
  `Bash(*.config/gh/*)`, `Bash(*.git-credentials*)`, `Bash(*.credentials.json*)`, `Bash(*splunk.secret*)`,
  `Bash(*user-seed.conf*)`, `Bash(*.tfstate*)`
- denied `Bash(gh auth token*)`, `Bash(az account get-access-token*)`
- denied `Bash(git * --output*)`, `Bash(git * --no-index*)`, `Bash(git * --ext-diff*)`
- added `Read()`/`Edit()` denies for `~/.config/gh/**`, `~/.git-credentials`, `~/.claude/.credentials.json`

### Verification
`jq` validates the file. Restart Claude Code so the new rules certainly apply, then check with `/permissions`.

### Lesson
- An allow rule allows every option of a command, so "read-only" is only as true as the command's most dangerous flag.
- Protect secrets in layers: gitignore, `Read()`/`Edit()` denies, Bash denies on the *paths*, and the pre-commit check.
- OS-level sandboxing (Phase 6 option) is the only real boundary.

### Sources
- Claude Code permissions (what Read/Edit rules cover; wildcard patterns): <https://code.claude.com/docs/en/permissions>
- Claude Code sandboxing: <https://code.claude.com/docs/en/sandboxing>

---

## ISS-009: Denylist patches were still bypassable

- **Date:** 2026-11-21 · **Phase:** 0 · **Component:** Claude Code permissions (`.claude/settings.json`) · **Status:** Resolved

### Symptom
The automated security review of the ISS-008 fix found three more bypasses:
1. `gh auth status --show-token` (or `-t`) prints the GitHub token, and `Bash(gh auth status *)` allowed it.
2. **Many git commands accept unambiguous abbreviations of long options**, so a deny on `--output` might be bypassed
   with `--out=<file>`. Tested on git 2.43: `git status --shor` was accepted; `git diff --sta` and `git log --onel`
   were rejected. Behavior varies by command and version, so string denies on option names are fragile either way.
3. Not every `Read()` deny had a Bash twin. For example, `jq . <file>.pem` was still auto-allowed.

### Root cause
The ISS-008 fix kept **broad allow rules** (`git diff *`, `cat *`, `jq *`, …) and tried to subtract the dangerous cases
with deny patterns. A denylist of command strings can't enumerate every flag, abbreviation, path spelling or program.

### Fix
- **Allow list narrowed to exact forms:**
  - git status/diff/log/show only in fixed safe forms (e.g. `git diff --stat`, `git log --oneline -10`)
  - `gh auth status` without flags
  - `cat`, `head`, `tail` and `jq` removed from allow (Claude uses its Read/Glob/Grep tools, which honor deny rules)
  - everything else prompts
- **Denies kept as defense in depth:**
  - a Bash twin for every `Read()` deny path
  - abbreviation-aware git denies (`--out*`, `--no-i*`, `--ext*`)
  - `gh auth status -*`, `gh *show-token*`, `az *--debug*`

### Verification
`jq` validates the file. The leak check is clean. Restart Claude Code, then check `/permissions`.

### Lesson
- **Prefer narrow, exact allow rules over broad allows patched with denies.** A human prompt is a better control than an
  incomplete denylist.
- Don't click "always allow" for broad patterns.
- An OS-level sandbox remains the only hard boundary (optional, Phase 6).

### Sources
- Claude Code permissions: <https://code.claude.com/docs/en/permissions>
- gitcli, "Abbreviating long options" (read locally with `git help cli`, git 2.43): many commands accept a unique
  prefix of a long option. Online: <https://git-scm.com/docs/gitcli> (URL to verify)

---

## ISS-010: Tag key saved with a trailing space

- **Date:** 2026-11-21 · **Phase:** 1 · **Component:** Azure portal (Tags) · **Status:** Resolved

### Symptom
The portal showed `owner : samir` on `rg-splunklab-gwc` and `vnet-splunklab-gwc`, but the CLI showed a different key:
```
$ az group show -n rg-splunklab-gwc --subscription "Samir" --query "tags" -o json
{ ..., "owner ": "samir", ... }
```
No error anywhere: the trailing space is invisible in the portal.

### Environment
Azure portal (Create resource group › Tags; Create virtual network › Tags), az CLI in WSL.

### Root cause
Suspected: a trailing space was typed into the tag name on the RG's Tags tab. The VNet wizard's tag-name dropdown
**suggests tag names that already exist in the subscription**, so picking `owner ` there copied the mistake to the VNet.
(Not observed at the moment of input, hence "suspected".)

### Fix
For each resource: Portal › <resource> › Tags › delete the `owner` row › add `owner` (typed by hand, no suggestion)
= `samir` › Apply.

### Verification
- `az group show … --query tags` and `az network vnet show … --query tags` show the key `"owner"`.
- `az tag list --subscription "Samir"` lists only `owner` (count 2), no `"owner "` left, so the portal won't suggest it again.

### Lesson
- After every portal create, **verify tags with the CLI**: the portal hides whitespace.
- Type tag names instead of picking suggestions; one bad key spreads through the suggestion list.
- Phase 6: tags defined once in Terraform remove this class of error.

### Sources
- Azure tags: <https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/tag-resources> (URL to verify)

---

## ISS-011: Leak check flagged prose as a secret assignment

- **Date:** 2026-11-21 · **Phase:** 1 · **Component:** `scripts/check-public-safe.sh` · **Status:** Resolved

### Symptom
```
$ scripts/check-public-safe.sh --all
  .../docs/architecture/network.md:92: secret assignment (use a <placeholder>)
  .../docs/decisions.md:943: secret assignment (use a <placeholder>)
check-public-safe: 2 finding(s). Fix or redact before committing.
```
Both lines were prose about the Tailscale auth key: the word "secret", then a colon, then "never in the repo".
No real secret.

### Environment
Laptop (WSL), repo root, while writing ADR-024 and `network.md`.

### Root cause
The pattern `re_secret_assign` matches `secret|password|token|…` followed by `=` or `:` and a non-placeholder
character. "secret", a colon and a word look like `key: value` to the regex. (Quoting the phrase in this issue
triggered the check again, so it is described in words here.)

### Fix
Reworded both lines without a colon after the keyword ("treat it as a secret and never put it in the repo").
The check was not weakened.

### Verification
`scripts/check-public-safe.sh --all` → `clean (51 file(s) scanned)`.

### Lesson
- In docs, don't follow the words secret, password or token with a colon and more words; rephrase instead of
  bypassing the check.
- False positives are the price of a simple regex; keep the check strict and fix the wording.

### Sources
- `scripts/check-public-safe.sh` (pattern `re_secret_assign`)
