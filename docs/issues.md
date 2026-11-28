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
| [ISS-012](#iss-012-b-series-v1-sizes-notavailableforsubscription-despite-bs-quota-10) | 2026-11-22 | 1 | Azure VM sizes / quota | B-series v1 `NotAvailableForSubscription` despite BS quota 10 | Resolved |
| [ISS-013](#iss-013-jmespath-has-no-to_lower-in-az---query) | 2026-11-22 | 1 | az CLI | JMESPath has no `to_lower()` in `--query` | Resolved |
| [ISS-014](#iss-014-az-consumption-usage-list-returns-no-cost-data) | 2026-11-22 | 1 | az CLI (Cost Management) | `az consumption usage list` returns no cost data | Workaround |
| [ISS-015](#iss-015-tailnet-policy-save-rejected-test-placeholder-kept-its-angle-brackets) | 2026-11-23 | 1 | Tailscale (policy file) | Policy save rejected: test placeholder kept its angle brackets | Resolved |
| [ISS-016](#iss-016-gw-01-vm-agent-unresponsive-after-the-private-ip-change-mana-vf-eth1-got-an-ip) | 2026-11-23 | 1 | Azure VM / MANA / guest networking | `gw-01` agent unresponsive after the private-IP change; MANA VF `eth1` got an IP | Resolved |
| [ISS-017](#iss-017-auto-shutdown-did-not-fire-on-short-lead-tests) | 2026-11-24 | 1 | Azure Auto-shutdown schedule | Auto-shutdown did not fire on short-lead tests | Resolved |
| [ISS-018](#iss-018-az-vm-list-usage-currentvalue-is-a-string-so-a-numeric---query-filter-fails) | 2026-11-26 | 2 | az CLI | `az vm list-usage` `currentValue` is a string: numeric `--query` filter fails | Resolved |
| [ISS-019](#iss-019-create-vm-wizard-unable-to-validate-create-greyed-out-non-ascii-characters-in-custom-data) | 2026-11-26 | 2 | Azure portal (Create VM) | "Unable to validate", Create greyed out: non-ASCII characters in custom data | Resolved |
| [ISS-020](#iss-020-always-allow-clicks-rewrote-the-committed-claudesettingsjson-broad-az-disk--one-off-rules) | 2026-11-26 | 2 | Claude Code permissions | "Always allow" clicks rewrote the committed `.claude/settings.json` (broad `az disk *`, one-off rules) | Workaround |
| [ISS-021](#iss-021-mobaxterm-ssh-splk-sa-01-could-not-resolve-hostname-while-ping-by-ip-works) | 2026-11-26 | 2 | SSH client (MobaXterm) / split DNS | MobaXterm `ssh splk-sa-01`: "Could not resolve hostname" while ping by IP works | Resolved |
| [ISS-022](#iss-022-firewalld-invalid_service-not-well-formed-a-double-hyphen-inside-an-xml-comment) | 2026-11-27 | 2 | firewalld | `INVALID_SERVICE … not well-formed`: a `--` inside an XML comment | Resolved |
| [ISS-023](#iss-023-checks-right-after-systemctl-restart-splunkd-returned-000-splunkd-not-listening-yet) | 2026-11-28 | 2 | splunkd / systemd | Checks right after `systemctl restart Splunkd` returned `000`: splunkd not listening yet | Resolved |
| [ISS-024](#iss-024-_internal-timeline-seemed-to-stop-at-1016-results-paginated-at-20-rows) | 2026-11-28 | 2 | Splunk Web (search) | `_internal` timeline seemed to stop at 10:16: results paginated at 20 rows | Resolved |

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
TODO (phase 2): find the az CLI way to list inherited assignments (e.g. via `--scope` on the subscription)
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
Done 2026-11-22: walked `list-publishers` → `list-offers` → `list-skus` per publisher (fast). URN:
`resf:rockylinux-x86_64:9-base` (Gen2), see [ADR-025](decisions.md#adr-025-rocky-linux-9-image-resf-9-base-gen2).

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

---

## ISS-012: B-series v1 sizes NotAvailableForSubscription despite BS quota 10

- **Date:** 2026-11-22 · **Phase:** 1 · **Component:** Azure VM sizes / quota · **Status:** Resolved (plan changed: ADR-026)

### Symptom
```
$ az vm list-skus -l germanywestcentral --resource-type virtualMachines --all --subscription "Samir" --query "<allowed sizes>" -o table
Size              Family               Zones    Restrictions
----------------  -------------------  -------  ----------------------------------------------------------------------
Standard_B1ls     standardBSFamily     2,1,3    Location:NotAvailableForSubscription; Zone:NotAvailableForSubscription
Standard_B1ms     standardBSFamily     2,1,3    Location:NotAvailableForSubscription; Zone:NotAvailableForSubscription
Standard_B1s      standardBSFamily     2,1,3    Location:NotAvailableForSubscription; Zone:NotAvailableForSubscription
Standard_B2ms     standardBSFamily     2,1,3    Location:NotAvailableForSubscription; Zone:NotAvailableForSubscription
Standard_B2s      standardBSFamily     2,1,3    Location:NotAvailableForSubscription; Zone:NotAvailableForSubscription
Standard_D2s_v3   standardDSv3Family   2,1,3
Standard_D2s_v6   StandardDsv6Family   1,2,3
Standard_D2s_v7   StandardDsv7Family   1
```
At the same time `az vm list-usage` showed `Standard BS Family vCPUs  0  10`.

### Environment
Laptop (WSL), az CLI 2.86.0, Germany West Central, subscription "Samir". Found during the `gw-01` size decision,
before any VM existed ([ADR-018](decisions.md#adr-018-vm-sizing-per-role) planned B1s for `gw-01` and B2ms for
`mgmt-01/02`, `hf-01`).

### Root cause
B-series v1 is End of Life (retiring 2028-11-15) and capacity-restricted since July 2026. Microsoft: *"Quota is an
approved limit; it isn't a capacity reservation or guarantee."* Suspected link: the docs never use the string
`NotAvailableForSubscription`, so tying it to the capacity restriction is an inference. It is consistent with the
restriction, although the docs say subscriptions with approved quota can still deploy.

### Fix
No workaround: the size plan changed. [ADR-026](decisions.md#adr-026-vm-sizes-current-generation-only): current
generation only (v6/v7); `gw-01` = D2s_v6; ADR-018 superseded. Dsv3 (the old fallback) is End of Life and
capacity-restricted too.

Check to run before planning any size:
```
# laptop (WSL)
az vm list-skus -l germanywestcentral --resource-type virtualMachines --all --subscription "Samir" \
  --query "[?name=='Standard_D2s_v6'].{size:name, restrictions:join('; ', restrictions[].reasonCode)}" -o table
```

### Verification
The same query shows no restrictions for D2s_v3, D2s_v6 and D2s_v7. Final proof is the `gw-01` deployment.

### Lesson
Quota is not capacity. Before planning a size, check `az vm list-skus --all` for restrictions and the retirements
page for its lifecycle.

### Sources
- Retirements and capacity restrictions: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions> (verified 2026-11-22)
- B-series v1: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bv1-series> (verified 2026-11-21)

---

## ISS-013: JMESPath has no to_lower() in az --query

- **Date:** 2026-11-22 · **Phase:** 1 · **Component:** az CLI · **Status:** Resolved

### Symptom
```
$ az vm image list-publishers -l germanywestcentral --subscription "Samir" \
    --query "[?contains(to_lower(name),'rocky') || contains(to_lower(name),'resf') || contains(to_lower(name),'ciq')].name" -o tsv
ERROR: Invalid jmespath query supplied for `--query`: Unknown function: to_lower()
To learn more about --query, please visit: 'https://learn.microsoft.com/cli/azure/query-azure-cli'
```

### Environment
Laptop (WSL), az CLI 2.86.0. Claude wrote the query.

### Root cause
`--query` uses JMESPath. Its built-in functions (`contains`, `starts_with`, `join`, `length`, `sort_by`, …) include
no case conversion.

### Fix
```
# laptop (WSL)
az vm image list-publishers -l germanywestcentral --subscription "Samir" --query "[].name" -o tsv | grep -i -E 'rocky|resf|ciq'
```

### Verification
Returned `resf`, `ciq` and the legacy RESF publisher ID.

### Lesson
JMESPath has no lower/upper functions. Filter case-insensitively with `grep -i` after `-o tsv`, or match exact case.

### Sources
- Azure CLI `--query`: <https://learn.microsoft.com/cli/azure/query-azure-cli> (URL to verify)
- JMESPath built-in functions: <https://jmespath.org/specification.html#built-in-functions> (URL to verify)

---

## ISS-014: az consumption usage list returns no cost data

- **Date:** 2026-11-22 · **Phase:** 1 · **Component:** az CLI (Cost Management) · **Status:** Workaround

### Symptom
```
$ az consumption usage list --start-date 2026-11-01 --end-date 2026-11-22 --subscription "Samir" -o json
# output summarized by a local script that counts fields without printing IDs:
fields: billableQuantity, consumedService, costCenter, id, instanceName, invoiceId, meterDetails, meterId, name,
        pretaxCost, product, subscriptionGuid, subscriptionName, tags, type, usageEnd, usageQuantity, usageStart
sample pretaxCost/usageQuantity/billableQuantity: None None None
records: 105  without a cost value: 105  currency:
TOTAL month-to-date: 0.00
```
`usageStart` was empty too. The same day, the portal's Cost analysis showed **€13.18** month-to-date for the same
subscription.

### Environment
Laptop (WSL), az CLI 2.86.0. Subscription plan: *Azure Plan*, where Cost Management works in the portal
([azure-environment.md](azure-environment.md)).

### Root cause
Suspected, not verified: `az consumption usage list` prints the legacy usage-record fields (`pretaxCost`,
`usageStart`, `usageQuantity`). An Azure Plan subscription (Microsoft Customer Agreement) returns "modern" usage
records with other field names (e.g. `costInBillingCurrency`, `date`, `quantity`), so the legacy fields come out
empty. The raw API response was not inspected.

### Fix
```
# Workaround (portal): Subscriptions › Samir › Cost Management › Cost analysis
#   scope must say "Samir"; View: AccumulatedCosts; range: this month
# "Is anything billing right now?": check the inventory, which has no lag (laptop, WSL, read-only)
az resource list --subscription "Samir" -o table
```
`scripts/lab-status.sh` (2026-11-24) leaves costs out; use the portal path above. The Cost Management Query API
(`az rest` POST to `Microsoft.CostManagement/query`) was not tested.

### Verification
Portal Cost analysis, 2026-11-22: €13.18 month-to-date, all from two pre-lab resource groups deleted on 2026-11-21;
`rg-splunklab-gwc` €0. `az group list` and `az resource list` show only free resources (VNet, NSGs, NetworkWatcher).

### Lesson
Empty cost fields from the CLI don't mean €0. Read costs in the portal; answer "is anything billing now?" from the
resource inventory.

### Sources
- `az consumption usage`: <https://learn.microsoft.com/en-us/cli/azure/consumption/usage> (URL to verify)
- Usage details best practices (legacy vs modern records): <https://learn.microsoft.com/en-us/azure/cost-management-billing/automate/usage-details-best-practices> (URL to verify)
- Cost Management Query API: <https://learn.microsoft.com/en-us/rest/api/cost-management/query/usage> (URL to verify)

---

## ISS-015: Tailnet policy save rejected: test placeholder kept its angle brackets

- **Date:** 2026-11-23 · **Phase:** 1 · **Component:** Tailscale (policy file) · **Status:** Resolved

### Symptom
Tailscale admin console › Access controls › JSON editor › Save:
```
Error: test(s) failed
test(s) failed for user: <you@example.com>
    [acl test error]: address "tag:subnet-router:22" (protocol "tcp"): want: Accept, got: Drop
```
(The real login email, still inside angle brackets, is redacted here.)

### Environment
`console.tailscale.com`, Personal (Free) plan, brand-new tailnet with no devices. Policy pasted from
[`infra/tailscale/policy.hujson`](../infra/tailscale/policy.hujson) ([ADR-032](decisions.md#adr-032-tailnet-policy-tagged-subnet-router-least-privilege-grants-auto-approved-routes)).

### Root cause
The repo file uses `<admin-email>` as a placeholder in 3 places in `tests`. Only the text inside the brackets was
replaced, so the test user was literally `<…>`: an unknown user that matches no `autogroup:member` grant, so every
"accept" assertion got Drop. Test 1 (deny only) passed trivially for the same reason.

### Fix
```
# console only (never in the repo): remove the brackets in all 3 places in "tests"
"<admin-email>:22"        ->  "you@example.com:22"
"src": "<admin-email>"    ->  "src": "you@example.com"
```
The repo file's header comment now says to drop the brackets and points to this issue.

### Verification
"Saved tailnet policy file": both tests pass. Test 2 (accept `tag:subnet-router:22`) passing shows that tags resolve
without any tagged device, so test 1 proves that a grants-only policy is deny by default (ADR-032 consequence).

### Lesson
Say "replace including the brackets" for placeholders. Pair every deny test with an accept test: the accept test
caught this; a deny-only test would have passed silently.

### Sources
- Tailscale policy syntax (`tests`): <https://tailscale.com/kb/1337/policy-syntax> (verified 2026-11-23 via docs-verifier)

---

## ISS-016: gw-01 VM agent unresponsive after the private-IP change; MANA VF eth1 got an IP

- **Date:** 2026-11-23 · **Phase:** 1 · **Component:** Azure VM / MANA / guest networking · **Status:** Resolved (2026-11-24)

### Symptom
- Portal Run Command (RunShellScript, [`infra/tailscale/gw-01-bootstrap.sh`](../infra/tailscale/gw-01-bootstrap.sh)):
  "Script execution in progress..." for 22 minutes. Activity log: "Run Command on Virtual Machine" Started / Accepted
  (HTTP 202) at 19:41:57 UTC, then **Failed** at 20:04:13 UTC, 2 s after our deallocate. The portal then showed
  "Script execution complete" with **empty output**.
- `az vm get-instance-view` at 19:55 UTC (the portal had shown Agent status Ready, version 2.16, at about 19:40):
  ```
  "agent": "Not Ready", "agentMsg": "VM Agent is unresponsive.", "extensions": [], "handlers": null
  ```
- Serial log (boot diagnostics), cloud-init network table and kernel messages, per boot:
  ```
  boot 1 (19:29 UTC, created, IP .4):     eth0 10.10.5.4/24    eth1 (no address)          agent Ready
  boot 2 (19:36 UTC, after the IP change): eth0 10.10.5.10/24   eth1 10.10.5.10/24          agent Ready once, then unresponsive
  boot 3 (20:14 UTC, started by Samir):   eth0 10.10.5.10/24   eth1 10.10.5.10/24          agent never Ready (still "Not Ready" 7 min after boot)
  boots 2 and 3, routes: 0.0.0.0/0 and 168.63.129.16/32 via 10.10.5.1 on eth1 (listed first) and on eth0
  every boot: "hv_netvsc ... eth0: Data path switched to VF: eth1" / "switched from VF" / "mana ... Link DOWN" / "Link ACTIVE"
  ```
- Resource health: the IP change was a full **"Stopping and deallocating"** (23:36:14 GMT+4) then **"Started"**
  (23:36:24), not a guest reboot. After the failed Run Command: "Unavailable: Provisioning failure ... guest operating
  system issues or incorrect user run scripts" (00:04:12–00:14:39 GMT+4).

### Environment
`gw-01`: Standard_D2s_v6 (accelerated networking required: MANA), `resf:rockylinux-x86_64:9-base` 9.9.20261112,
kernel 5.14.0-741.22.1.el9_9, cloud-init 24.4-8.el9_8.1.rocky.0.1, WALinuxAgent 2.16, Trusted launch
(Secure Boot, vTPM). Private IP changed dynamic .4 → static .10 on the NIC (portal; see
[build log entry 6](../infra/azure/portal-build-log.md)).

### Root cause
**Found 2026-11-24** in the guest's own logs (`/var/log/messages`, `/var/log/cloud-init.log`), read through the Serial
Console (GRUB → `rd.break` → `chroot /sysroot`). The logs confirm it; the test (change only this one thing, then
reboot) is pending.
1. **Boot 1** (19:29 UTC): cloud-init writes two files *after* udev has already named the NICs, so they have no effect
   on this boot:
   - `/etc/sysconfig/network-scripts/ifcfg-eth0` (`DEVICE=eth0`, `HWADDR=<mac>`)
   - `/etc/udev/rules.d/70-persistent-net.rules` (MAC + `DRIVERS=="hv_netvsc"`)
2. **Every later boot** (19:36, 20:14, 07:20, 07:32): RHEL's `/usr/lib/udev/rules.d/60-net.rules` (package
   `initscripts-rename-device`) runs `/lib/udev/rename_device` for any Ethernet NIC (`DRIVERS=="?*"`).
   - `rename_device` returns the `DEVICE=` of the `ifcfg-*` file whose `HWADDR` matches the NIC's MAC, matching **by
     MAC only**.
   - The VF shares eth0's MAC, so udev tries to rename `eth1` to `eth0`:
     ```
     systemd-udevd: eth0: Failed to rename network interface 3 from 'eth1' to 'eth0': File exists
     systemd: eth1: systemd-udevd failed to process the device, ignoring: File exists
     ```
3. udev abandons the VF's whole event, so `NM_UNMANAGED=1` from `10-azure-unmanaged-sriov.rules` and the older
   `68-azure-sriov-nm-unmanaged.rules` is never stored.
   - A systemd developer confirms exactly this in Red Hat Bugzilla 1990786 (the same bug on RHEL 9.0, from before
     MANA, with Mellanox VFs): "queued NM_UNMANAGED property assignment is discarded".
   - The upstream v252 source agrees: the rename error returns before the udev database update.
4. NetworkManager manages `eth1` (Azure's DHCP answers by MAC, so the VF gets the same IP):
   ```
   settings: (eth1): created default wired connection 'Wired connection 1'
   dhcp4 (eth1): state changed new lease, address=10.10.5.10
   policy: set 'Wired connection 1' (eth1) as default for IPv4 routing and DNS
   ```
5. Traffic to the WireServer (168.63.129.16) prefers the VF and breaks when the data path leaves the VF. The agent goes
   unresponsive.

**The IP change was not the cause.** It only caused the first reboot: any VM from this image breaks on its second
boot, so recreating `gw-01` would not have helped.

Ruled out:
- `70-persistent-net.rules`: driver-aware, and written with the same 103 bytes on every boot.
- A saved NetworkManager profile: `system-connections/` is empty.
- A missing udev rule: `azure-vm-utils` 0.7.0 is installed and its rule is present.

Original hypotheses (2026-11-23), kept for the record:
- Since the IP change, every boot puts an IP on the MANA VF (`eth1`). On Azure the VF shares eth0's MAC and carries
  traffic transparently under the synthetic NIC; it must stay unconfigured (ADR-025 first-boot check). With `eth1`
  holding the preferred routes (including the WireServer 168.63.129.16), traffic is blackholed whenever the data path
  leaves the VF, so the agent can't report and Run Command never gets a handler.
- Boot 1 was correct and boots 2–3 are not, so something was **saved in the guest** after boot 1 and survives
  deallocate/start. Candidates: (a) cloud-init re-rendered the network config after the IP change, matching only by
  MAC (shared by eth0 and eth1); (b) a NetworkManager profile; (c) a missing or ineffective udev "unmanaged" rule
  (azure-vm-utils). Not inspected inside the guest yet.
- Daily deallocate/start is the same cycle as the IP change, so this would recur every session until fixed.

Docs check (docs-verifier, 2026-11-24):
- Microsoft: "IP addresses are assigned only to the synthetic interface". So `eth1` holding an IP breaks the one
  documented guest rule.
- The VF is kept out of NetworkManager by a udev rule: `/usr/lib/udev/rules.d/10-azure-unmanaged-sriov.rules`
  from `azure-vm-utils` ≥ 0.6.0. It matches `DRIVERS=="mana|mlx4_core|mlx5_core"` and the 0x800 flag bit, and sets
  `NM_UNMANAGED=1` / `ID_NET_MANAGED_BY=unmanaged`. It's the same rule for MANA and Mellanox. Rocky 9.8+ Marketplace
  images ship the package, so the 9.9 image should have it (checked in the guest: 0.7.0 installed, rule present).
- cloud-init's Azure datasource applies the network config **on every boot**. This makes suspect (a) stronger. Boot 2
  combined the IP change with a deallocate/start, so the evidence can't separate the two triggers.
- The "Data path switched to/from VF" kernel lines appear 2–3 times at startup and are **normal** per Microsoft. They
  are not evidence of the fault by themselves.
- Kernel 5.14.0-741 is above the MANA minimum for Rocky 9.6 (5.14.0-570.52.1).
- Not documented: a VF getting an IP after a private-IP change; whether Secure Boot blocks GRUB edits; a Rocky/RHEL 9
  section on Microsoft's GRUB single-user page (it covers RHEL 7/8).

### Fix
Done (2026-11-24). Approach chosen by Samir: **Serial Console repair**.
- Rejected: recreating the VM (finds no root cause, and boot 2's two triggers can't be separated).
- Rejected: `az vm repair` (extra resources, and Premium SSD by default, which the policy denies).

Steps:
1. ✅ docs-verifier: Microsoft guidance for MANA / accelerated networking on RHEL-family images with cloud-init and
   NetworkManager (findings under Root cause).
2. ✅ In-guest evidence without the agent:
   - Path: Serial Console → GRUB (`Esc`, then `e` on the default entry) → append `rd.break` →
     `mount -o remount,rw /sysroot` → `chroot /sysroot`.
   - GRUB editing works with Secure Boot on.
   - Read: the udev rules, `ifcfg-eth0`, `/var/log/messages` and `/var/log/cloud-init.log` (findings under Root
     cause).
3. ✅ Fix chosen by Samir: **mask `60-net.rules`**:
   ```bash
   # gw-01, in the rd.break chroot
   ln -s /dev/null /etc/udev/rules.d/60-net.rules   # udev(7): a same-name file in /etc overrides /usr/lib; /dev/null disables it
   touch /.autorelabel                              # files created without SELinux policy loaded are unlabeled
   reboot -f                                        # after leaving the chroot
   ```
   - No temporary password was set. The agent coming back Ready is the proof, and later checks go through Run Command.
   - Rejected: removing `initscripts-rename-device`. `initscripts` requires it, so dnf would remove more packages.
   - Rejected as the fix: a NetworkManager-only guard (`[device] managed=0` for `driver:mana`, or
     `no-auto-default=*`). The udev event would still fail, and all of the VF's udev properties would be lost.
   - Not durable: editing `ifcfg-eth0` or removing `HWADDR`, because cloud-init rewrites the file on every boot.
4. ✅ Through Run Command, check the initramfs: `lsinitrd | grep -E '60-net|rename_device|ifcfg'`.
   - Bugzilla 1990786 says the rule can also be in the initramfs.
   - On `gw-01` it isn't, so no `dracut -f` is needed. Re-check after the first kernel update, which rebuilds the
     initramfs (whether dracut honours the `/etc` mask is not documented).
5. ✅ Prove it with a reboot, then a deallocate/start. Each time, check:
   - no "Failed to rename" in the journal
   - `eth1` without an IP
   - `NM_UNMANAGED=1` in `udevadm info` for `eth1`
   - agent Ready

   Bootstrap part 1 already ran by itself (see Verification). Re-run it only to see its first-boot checks.

### Verification
- **2026-11-24, first boot after the fix** (mask created 12:59 UTC; normal boot at 13:00 after the relabel boot):
  agent **Ready** at 13:02:19 UTC (version 2.16).
- Run Command (read-only checks) shows:
  - `ip -br addr`: `eth1 UP` without an address
  - `ip route`: default, 168.63.129.16 and 169.254.169.254 all on `eth0`
  - `nmcli`: `eth1:ethernet:unmanaged`
  - `udevadm info` on `eth1`: `AZURE_UNMANAGED_SRIOV=1`, `ID_NET_MANAGED_BY=unmanaged`, `NM_UNMANAGED=1`
  - no "Failed to rename" in this boot's journal
  - the mask is labeled `udev_rules_t`, so the relabel worked
- One change made every symptom go away, which proves the cause.
- Initramfs (`lsinitrd`): no `60-net.rules`, no `rename_device`; only the `ifcfg` dracut module and NetworkManager's
  ifcfg-rh plugin. `dracut -f` is not needed now. Re-check with `lsinitrd | grep -E '60-net|rename_device'` after the
  first kernel update.
- Side effect: the bootstrap part 1 Run Command from 2026-11-23 (marked Failed in the Activity log) **ran by itself
  at this boot**:
  - `/var/log/gw01-bootstrap.log` is dated 13:01; `tailscaled` started at 25 s and loaded `tun`.
  - Harmless: no secrets, idempotent, and `gw-01` is not logged in to the tailnet.
  - Observed behavior, not yet checked against the docs.
- **2026-11-24, deallocate/start test** (the daily cycle): deallocate 31 s, then start 43 s (`az vm start` returned;
  in the morning it hung).
  - Agent **Ready** at 13:10:11 UTC, provisioning succeeded at 13:10:12.
  - The same Run Command checks give the same results: `eth1` has no IP, all routes are on `eth0`, `eth1` is
    unmanaged, `NM_UNMANAGED=1`, no rename failures.
  - The bootstrap log still shows 13:01, so the queued Run Command ran once.
- `az vm get-instance-view` lists **no extensions** even right after a Run Command. So an empty list is not evidence
  that a Run Command didn't run.

### Lesson
- **Test the second boot.** Files that cloud-init writes during boot 1 only take effect from boot 2. A VM that works
  once after creation proves nothing about its daily deallocate/start.
- **The IP change was a coincidence of timing.** It only caused the first reboot. Look for what the failing boots have
  in common before blaming the last change.
- **RHEL 9 on Azure with accelerated networking:** RHEL's `rename_device` (`60-net.rules`) matches cloud-init's
  `ifcfg-eth0` `HWADDR` by MAC only, so it also hits the VF. Mask it (`/etc/udev/rules.d/60-net.rules -> /dev/null`)
  before the second boot. This is now the baseline for every Rocky 9 VM
  ([ADR-034](decisions.md#adr-034-rocky-linux-9-on-accelerated-networking-mask-60-netrules-before-the-second-boot)).
- **A failed udev rename aborts the whole event**: properties from every other rule (here `NM_UNMANAGED`) are lost.
- **After every start on MANA sizes, check:** `eth1` has no IP and `udevadm info` shows `NM_UNMANAGED=1`.
- **Without the agent there is still a way in:** Serial Console → GRUB `e` → `rd.break` → `chroot /sysroot`. The
  guest's own logs (`/var/log/messages`, `/var/log/cloud-init.log`) keep every boot, including the good one.
- **A Run Command that couldn't run can still run later.** It may execute hours afterwards, when the agent recovers,
  even though it shows "Failed" (observed; docs not checked).

### Sources
- Static private IP (portal path; the VM restarts): <https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/virtual-networks-static-private-ip> (verified 2026-11-23)
- Boot diagnostics / serial console prerequisites: <https://learn.microsoft.com/en-us/azure/virtual-machines/boot-diagnostics>, <https://learn.microsoft.com/en-us/troubleshoot/azure/virtual-machines/linux/serial-console-linux> (verified 2026-11-23)
- Accelerated networking overview: <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-overview> (verified 2026-11-22)
- MANA overview: <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-mana-overview> (verified 2026-11-22)
- How accelerated networking works (IP only on the synthetic NIC; data path switch messages normal; `rp_filter=2`): <https://learn.microsoft.com/azure/virtual-network/accelerated-networking-how-it-works> (verified 2026-11-24)
- azure-vm-utils (udev rule; Rocky 9.8+ ships it): <https://learn.microsoft.com/azure/virtual-machines/linux/azure-virtual-machine-utilities> (verified 2026-11-24)
- MANA on Linux (minimum kernels): <https://learn.microsoft.com/azure/virtual-network/accelerated-networking-mana-linux> (verified 2026-11-24)
- cloud-init 24.4 Azure datasource (network config applied per boot): <https://docs.cloud-init.io/en/24.4/reference/datasources/azure.html> (verified 2026-11-24)
- Serial console GRUB / single-user mode (RHEL 7/8 text only, `rd.break`): <https://learn.microsoft.com/troubleshoot/azure/virtual-machines/linux/serial-console-grub-single-user-mode> (verified 2026-11-24)
- udev(7), systemd 252 (`/etc` overrides `/usr/lib`; a `/dev/null` symlink disables a rules file): <https://www.freedesktop.org/software/systemd/man/252/udev.html> (verified 2026-11-24)
- Red Hat Bugzilla 1990786 (same bug on RHEL 9.0; failed rename discards `NM_UNMANAGED`; workaround: remove `60-net.rules` and `dracut -f`): <https://bugzilla.redhat.com/show_bug.cgi?id=1990786> (verified 2026-11-24)
- NetworkManager.conf (`driver:` device spec, `no-auto-default`, `[device] managed`): <https://networkmanager.dev/docs/api/latest/NetworkManager.conf.html> (verified 2026-11-24, unversioned page)
- How accelerated networking works in Linux VMs: <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-how-it-works> (URL to verify)

---

## ISS-017: Auto-shutdown did not fire on short-lead tests

- **Date:** 2026-11-24
- **Phase:** 1
- **Component:** Azure Auto-shutdown (`Microsoft.DevTestLab/schedules`)
- **Status:** Resolved (the 01:00 setting works; why the short-lead tests failed is not proven)

### Symptom
```
Test 1 (session 06): time 17:45, saved 17:43. Not fired 3 min later; test dropped.
Test 2 (session 07): time 19:24, set at 19:04. PowerState/running at 19:33, 19:34 and 19:35. No email.
```
All times UTC+4. Nothing in between shows a `deallocate` action in the activity log (queried at about 19:33; entries can
arrive late).

### Environment
`gw-01` (D2s_v6, Germany West Central), schedule `shutdown-computevm-gw-01`: Enabled, `ComputeVmShutdownTask`, time zone
UTC+4, email 30 minutes before, target `gw-01`. Laptop WSL, az CLI. Auto-shutdown was never seen to fire before.

### Root cause
Not proven for the short-lead tests. Checked or considered:
- Ruled out: wrong time, time zone, status or target (read back after the change).
- Documented rule, doesn't fit: a change within 30 minutes before the **previously** scheduled time takes effect the next
  day. The previous time was 01:00, the edits were at 17:42 and 19:04.
- **Best guess, not documented:** with a 30-minute notification, a run closer than 30 minutes is skipped. Both tests had a
  shorter lead (2 and 20 minutes); the run that worked had more than 5 hours.
- Less likely: a trigger delay. The real run started 2 minutes late; test 2 had not fired after 11.
- Unexplained: one schedule write failed with `BadRequest` at 19:03:54. Session 07's own write succeeded at 19:04. It may
  have been a manual attempt; not confirmed. The activity log also shows a successful write at 19:10, not explained.

### Fix
The time was set back to `0100` with `az resource update ... --set properties.dailyRecurrence.time=0100` (19:38), and
`gw-01` was left running so that the 01:00 run tested the setting we keep. No other change was needed.

### Verification
2026-11-25, all times UTC+4:
- 00:31: the notification email arrived (screenshot from Samir).
- 01:01:53: `virtualMachines/deallocate/action` started; 01:02:07 succeeded. The caller is an **app** ("Azure Lab
  Services"), not a user, so nobody stopped it by hand. That this app runs the DevTest Labs schedules is inferred.
- 11:39: `scripts/lab-status.sh` shows `VM deallocated`; instance view `PowerState/deallocated`. **ADR-027 passes.**
- **Graceful:** the guest journal shows `hv_utils: Shutdown request received - graceful shutdown initiated`, systemd
  stopping every service within 2 seconds, and a clean XFS mount at the next boot.

### Lesson
- Test a schedule with a lead longer than its notification time: the email is visible evidence that the scheduler picked
  up the change.
- `PowerState/deallocated` is the only pass: the docs don't say whether Auto-shutdown deallocates. In our lab it does.
- The activity log's caller type (`claims.idtyp`: `app` or `user`) shows whether a schedule or a person stopped a VM.
- TODO (phase 2): `gw-01` needed 2 seconds to stop; an indexer needs longer. Check how long Azure waits for the guest
  before it cuts the power, against splunkd's stop timeout.

### Sources
- DevTest Labs auto-shutdown (30-minute rule): <https://learn.microsoft.com/en-us/azure/devtest-labs/devtest-lab-auto-shutdown> (verified 2026-11-24)
- Auto-shutdown a VM: <https://learn.microsoft.com/en-us/azure/virtual-machines/auto-shutdown-vm> (verified 2026-11-24)
- REST, global schedules: <https://learn.microsoft.com/en-us/rest/api/dtl/global-schedules/create-or-update?view=rest-dtl-2018-09-15> (verified 2026-11-24)
- VM states and billing: <https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing> (verified 2026-11-24)
- `az vm` reference (`auto-shutdown --time` is UTC): <https://learn.microsoft.com/en-us/cli/azure/vm> (verified 2026-11-24)

---

## ISS-018: az vm list-usage currentValue is a string, so a numeric --query filter fails

- **Date:** 2026-11-26 · **Phase:** 2 · **Component:** az CLI · **Status:** Resolved

### Symptom
```
$ az vm list-usage --location germanywestcentral --subscription "Samir" \
    --query "[?currentValue > \`0\` || contains(name.value, 'DSv6') || ...]" -o table
ERROR: The command failed with an unexpected error. Here is the traceback:
ERROR: '>' not supported between instances of 'str' and 'int'
```

### Environment
Laptop (WSL), az CLI 2.86.0. Claude wrote the query (session-start lab check).

### Root cause
The `currentValue` and `limit` fields come back as **strings** (`"2"`), not numbers. A JMESPath comparison
between a string and a number (`` `0` ``) raises a Python `TypeError` inside az instead of returning false.

### Fix
```
# laptop (WSL): compare as strings, and match names on localName
az vm list-usage --location germanywestcentral --subscription "Samir" \
  --query "[?currentValue != '0' || contains(localName, 'DSv6') || contains(localName, 'DSv7')].{name:localName, used:currentValue, limit:limit}" -o table
```

### Verification
Returned Dsv6 2 / 10, Total Regional 2 / 33, plus the non-zero rows.

### Lesson
Check a field's JSON type (`-o json`) before comparing it in `--query`. For numeric comparisons on string fields,
use `to_number(currentValue) > \`0\``. That variant was not tested here. Related: ISS-013 (JMESPath limits).

### Sources
- Azure CLI `--query`: <https://learn.microsoft.com/cli/azure/query-azure-cli> (URL to verify)
- JMESPath `to_number`: <https://jmespath.org/specification.html#to-number> (URL to verify)

---

## ISS-019: Create-VM wizard "Unable to validate", Create greyed out: non-ASCII characters in custom data

- **Date:** 2026-11-26
- **Phase:** 2
- **Component:** Azure portal (preview Create-VM experience, Advanced › Custom data)
- **Status:** Resolved

### Symptom
```
Unable to validate. Deployment options are unavailable.
```
Red banner on Review + create, **Create greyed out**. Clicking the banner showed no details. The yellow
`Unable to retrieve prices and legal terms` appeared as well, but `gw-01` showed it too and was created fine
(build log entry 6), so it is not the cause.

### Environment
- Azure portal, preview Create-VM experience ("This is a preview of a new Create-VM experience"), browser on Windows.
- VM `splk-sa-01`: `resf:rockylinux-x86_64:9-base` 9.9.20261112, D2s_v6, Trusted launch.
- Custom data: [`infra/azure/cloud-init/rocky9-baseline.yaml`](../infra/azure/cloud-init/rocky9-baseline.yaml) as of
  commit `74b4928`.

### Root cause
The custom data contained three `›` characters (U+203A, UTF-8 `e2 80 ba`) in a comment line. The same file with ASCII
`>` validates. The portal base64-encodes custom data in the browser. **Suspected mechanism** (not documented): a
Latin-1-only encoder (JavaScript `btoa()`) throws on characters outside Latin-1, and the wizard reports only "Unable to
validate". The az CLI (`--custom-data <file>`) encodes the file's bytes itself and is not affected.

Ruled out:
- Marketplace terms: `az vm image terms show --publisher resf --offer rockylinux-x86_64 --plan 9-base` → `accepted: true`
- Image: `az vm image show --urn resf:rockylinux-x86_64:9-base:latest` → 9.9.20261112, Gen2, TrustedLaunchSupported, NVMe
- Auto-shutdown at Create and vTPM, by changing one input at a time:

| Attempt | vTPM | Data disk | Auto-shutdown | Custom data | Create |
|---|---|---|---|---|---|
| 1 | Yes | 1 | on | file with `›` | greyed out |
| 2 | No | 1 | off | file with `›` | greyed out |
| 3 | No | none | off | none | enabled |
| 4 | Yes | 1 | off | ASCII-only file | enabled |

### Fix
```
# laptop (WSL), repo: replace the non-ASCII characters, then check (must print nothing / 0)
# infra/azure/cloud-init/rocky9-baseline.yaml line 5: "portal › Create VM › ..." -> "portal > Create VM > ..."
# plus a comment line: "Keep this file ASCII-only ..."
grep -nP '[^\x00-\x7F]' infra/azure/cloud-init/rocky9-baseline.yaml
```
- Paste custom data by copying from the file in VS Code (Ctrl+A, Ctrl+C), not from a chat window.
- Same change in `infra/tailscale/gw-01-bootstrap.sh` and `infra/tailscale/policy.hujson` for consistency. They had
  pasted fine into Run Command and the Tailscale console, but they are portal pastes too.

### Verification
- Attempt 4 (ASCII-only file, all else as in attempt 1 except auto-shutdown): Create enabled, summary `Cloud init: Yes`;
  `splk-sa-01` created (Provisioning succeeded, agent Ready).
- First boot (build log entry 10): `/etc/udev/rules.d/60-net.rules -> /dev/null`, `cloud-init status: done`,
  `config-bootcmd ran successfully`: the custom data arrived intact.

### Lesson
Anything pasted into a portal field (custom data, scripts) must be **ASCII-only**: check with
`grep -nP '[^\x00-\x7F]' <file>`. When a portal wizard fails with a generic message, change one input at a time.

### Sources
- Custom data and cloud-init on Azure VMs (base64, applied at first boot): <https://learn.microsoft.com/en-us/azure/virtual-machines/custom-data> (checked 2026-11-26)
- MDN `btoa()` (Latin-1 only): <https://developer.mozilla.org/en-US/docs/Web/API/Window/btoa> (URL to verify)

---

## ISS-020: "Always allow" clicks rewrote the committed .claude/settings.json (broad `az disk *`, one-off rules)

- **Date:** 2026-11-26
- **Phase:** 2
- **Component:** Claude Code permissions (`.claude/settings.json`)
- **Status:** Workaround

### Symptom
`git status` showed `.claude/settings.json` modified although Claude never edited it. The diff:
```
+      "Bash(az disk *)"                       <- from approving a read-only "az disk list ..." prompt
+      "Bash(xargs -n1 basename)"              <- from a pipe helper in a read-only check
+      "Bash(scripts/extract-session-screenshots.sh --dry-run screenshots/<session>/ ~/.claude/projects/<project>/<session-id>.jsonl)"
       (the whole "ask" block moved below "deny")
```
After Claude restored the file from git, the next "always allow" click wrote it again, **including the rules Claude had
removed**, and duplicated the two lines Claude had added.

### Environment
Claude Code in VS Code (WSL), session 11. The permission prompt's "always allow" option.

### Root cause
Suspected (observed, not checked against the docs): "always allow" saves a rule to the project's shared
`.claude/settings.json` (committed, soon public) and rewrites the **whole** file from Claude Code's in-memory copy
(hence the reorder, the re-added rules and the duplicates). The suggested rule can be broader than the command:
approving `az disk list ...` produced `Bash(az disk *)`. Ask rules still win over allow rules, so `az disk create/delete/update`
kept prompting, but `az disk grant-access` (a SAS URL that downloads the whole disk) has no ask verb and would have run
silently. That breaks the security rules ("never always-allow a state-changing pattern"; broad allow rules need an ADR).

### Fix
```
# laptop (WSL), repo: restore the committed version, then add only the read-only forms (ADR-031 pattern)
git checkout -- .claude/settings.json
#   + "Bash(az disk list *)", "Bash(az disk show *)" next to the other az list/show rules
git diff --stat -- .claude/settings.json      # must be "2 insertions"
```
- Workaround: answer prompts with **"Yes" (once)**, not "always allow". Wanted permanent rules are added by editing the
  file deliberately (and an ADR if broad).
- `/session-end` step 11 already shows the diff: check `.claude/settings.json` in it before every commit.

### Verification
`git diff -- .claude/settings.json` = the 2 read-only lines only; `jq empty` → valid JSON (2026-11-26, before the
commit).

### Recurrence
- 2026-11-26, session 12: an "always allow" click on a **subagent's** fetch prompt (docs-verifier) added
  `WebFetch(domain:www.kernel.org)`, `WebFetch(domain:docs.kernel.org)`, `WebFetch(domain:tuned-project.org)` and
  again moved the `ask` block below `deny`. The `ask` and `deny` lists were unchanged (same `jq -c` hash as `HEAD`).
- Kept (Samir): exact hosts of official upstream docs, read-only, no customer-owned subdomains (ADR-031). Claude moved
  the `ask` block back and added the hosts to the domain list in `.claude/rules/security-and-secrets.md`.
- Same session, a second click on a read-only WSL DNS check (`cat /etc/resolv.conf`, which links into `/mnt/wsl`;
  `getent hosts`) added `Read(//mnt/wsl/**)`, `Bash(getent hosts *)` and **`Read(//mnt/c/Users/**)`**: a no-prompt read
  of the whole Windows profile, including a Windows-side `.ssh/` (where a MobaXterm copy of the lab key would go) and
  `.azure/`. Removed all three (Samir), moved `ask` back, and added deny rules `Read/Edit(//mnt/c/Users/*/.ssh/**)`
  and `Read/Edit(//mnt/c/Users/*/.azure/**)`. The existing Bash twins `*.ssh/*` and `*.azure/*` already match those
  paths.
- Same session, a third click on a docs-verifier fetch added `WebFetch(domain:chrony-project.org)`,
  `WebFetch(domain:github.com)` and `WebFetch(domain:git.centos.org)`, and moved `ask` again. Claude advised dropping
  the last two (user-owned content); Samir kept `chrony-project.org` and `git.centos.org` and moved **`github.com` to
  ask** (prompts every time, beats any allow rule; `docs.github.com` stays allowed). `ask` moved back; hosts listed in
  the rules.
- At `/session-end`, a click on the screenshot-extract prompt saved the exact command as a one-off rule, including the
  session ID (a GUID): `check-public-safe.sh --all` blocked it. Removed (Samir); `ask` moved back again.
- 2026-11-27, session 13: a "don't ask again" click on Claude's local `xmllint --noout splunk/install/firewalld/
  splunk-web.xml` check added that exact command as an allow rule (`xmllint` isn't even installed on the laptop) and
  moved `ask` below `deny` again (entries unchanged). Claude recommended restoring the committed file; **Samir kept
  the change** (read-only, file-specific rule).
- Same session, at `/session-end`: clicks added the screenshot-extract command **with the session ID (a GUID)** again,
  plus two `echo "exit(…)=$?"` rules. `check-public-safe.sh --all` blocked the GUID; Claude removed that rule only
  (stricter, required for the commit); the two `echo` rules stay, like the `xmllint` one.

### Lesson
Every "always allow" click edits a committed, soon-public file, possibly with a broader rule than the command. Click
"Yes" once; review `.claude/settings.json` in every diff. Related: ISS-008, ISS-009. The machine-local
`.claude/settings.local.json` holds similar broad rules from earlier sessions (`az vm *`, `az network *`, `az resource *`,
`az monitor *`, `az consumption *`, `git add *`): TODO (phase 2): clean them up (e.g. `az resource invoke-action`,
`move`, `tag` match no ask verb).

### Sources
- Claude Code permissions (rule syntax, settings files, deny → ask → allow): <https://code.claude.com/docs/en/permissions> (URL to verify for "always allow" behavior)

## ISS-021: MobaXterm `ssh splk-sa-01`: "Could not resolve hostname" while ping by IP works

- **Date:** 2026-11-26
- **Phase:** 2
- **Component:** SSH client (MobaXterm on Windows) / Tailscale split DNS
- **Status:** Resolved

### Symptom
```
$ ping 10.10.3.21
Reply from 10.10.3.21: bytes=32 time=72ms TTL=63
$ ssh splk-sa-01
ssh: Could not resolve hostname splk-sa-01: Name or service not known
```

### Environment
MobaXterm Personal 25.2, local terminal on the Windows host, session 12. The Tailscale client runs on Windows (WSL has
none; WSL's resolver `10.255.255.254` is WSL's DNS tunnel to Windows), so WSL and Windows share routes and split DNS.

### Root cause
`splk-sa-01` is only a `Host` alias in WSL's `~/.ssh/config` (→ `splk-sa-01.splunklab.internal`, user `labadmin`, the
lab key). MobaXterm has its own home without that file, so it looked up the bare name, and Tailscale split DNS answers
only fully qualified names under `splunklab.internal`. The route was fine: `TTL=63` = one hop (`gw-01`) to a Linux host.

### Fix
```
# MobaXterm local terminal: FQDN test. A key error is the expected result: it proves name, route and port 22.
ssh labadmin@splk-sa-01.splunklab.internal
#   labadmin@splk-sa-01.splunklab.internal: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).
# Then a saved session: Session > SSH
#   Remote host splk-sa-01.splunklab.internal, username labadmin, port 22
#   Advanced SSH settings > Use private key: \\wsl.localhost\<distro>\home\<user>\.ssh\<lab-key>
```

### Verification
The saved session logs in with the key (`Authenticating with public key …`), no password. The key stays only in WSL.

### Lesson
Short host names are an ssh-config convenience, not DNS: every SSH client has its own config, so use the FQDN anywhere
else. Compare a new host key's fingerprint with the one WSL already trusts (`ssh-keygen -l -F <fqdn>` in WSL) instead
of typing `yes`. A Windows copy of the key would sit under `C:\Users\<you>\.ssh\`, now denied to Claude (ISS-020).

### Sources
- Split DNS answers only fully qualified names (verified 2026-11-24 on Windows):
  [`notes/linux/tailscale-tailnet-policy.md`](../notes/linux/tailscale-tailnet-policy.md)

## ISS-022: firewalld INVALID_SERVICE not well-formed: a double hyphen inside an XML comment

- **Date:** 2026-11-27
- **Phase:** 2
- **Component:** firewalld (custom service file, ADR-045)
- **Status:** Resolved

### Symptom
```
$ sudo firewall-cmd --check-config
Error: INVALID_SERVICE: not a valid service file: not well-formed (invalid token): line 6, column 29
$ sudo firewall-cmd --reload
Error: INVALID_SERVICE: not a valid service file: not well-formed (invalid token): line 6, column 29
$ sudo firewall-cmd --info-service=splunk-web
Error: INVALID_SERVICE: splunk-web
$ sudo firewall-cmd --permanent --zone=public --add-service=splunk-web
Error: INVALID_SERVICE: Zone 'public': 'splunk-web' not among existing services
$ sudo firewall-cmd --zone=public --list-services
ssh
```

### Environment
`splk-sa-01`, Rocky Linux 9, firewalld 1.3.4 (nftables), session 13. New file `/etc/firewalld/services/splunk-web.xml`
copied from the repo with `sudo tee` (ADR-045). Claude drafted the file.

### Root cause
The file's header comment listed the apply commands, e.g. `sudo firewall-cmd --reload`. XML 1.0 forbids the string
`--` inside a comment, so the parser stopped at line 6, column 29: the `--` of `--reload`. firewalld rejects the whole
file, so the service never loaded and every command naming `splunk-web` failed after it. The running firewall was not
affected: `--list-services` still answered `ssh`, the SSH session stayed up, and `--state` said `running` afterwards.

### Fix
```
# Repo: splunk/install/firewalld/splunk-web.xml, comment rewritten without command flags (apply steps moved to
# runbook splunk-install-rocky.md section 3). Copied again with sudo tee, then:
sudo firewall-cmd --check-config && echo "config OK"
sudo firewall-cmd --reload
sudo firewall-cmd --info-service=splunk-web
sudo firewall-cmd --permanent --zone=public --add-service=splunk-web
sudo firewall-cmd --reload
```

### Verification
`--check-config`: `success`, `config OK`. `--info-service=splunk-web`: `ports: 8000/tcp`. Zone `public`: `splunk-web
ssh`. `--state`: `running` before and after. Splunk Web login page loads from the laptop through Tailscale.

### Lesson
Never put command lines in an XML comment: `--` is illegal there. Keep how-to steps in the runbook. Validate before
applying: `firewall-cmd --check-config && firewall-cmd --reload`. A well-formed comment is fine (`--check-config` passes).

### Sources
- firewall-cmd(1) `--check-config` ("XML validity and semantics"):
  <https://firewalld.org/documentation/man-pages/firewall-cmd.html> (verified 2026-11-27)
- XML 1.0, section 2.5 Comments: the string `--` must not occur within comments: <https://www.w3.org/TR/xml/#sec-comments>
  (URL to verify)

## ISS-023: Checks right after systemctl restart Splunkd returned 000: splunkd not listening yet

- **Date:** 2026-11-28
- **Phase:** 2
- **Component:** splunkd / systemd (`Splunkd.service`)
- **Status:** Resolved

### Symptom
```
$ sudo systemctl restart Splunkd
# wait ~20 s: "active" comes before "ready" (Block A)
$ sudo ss -tlnp | grep ':8000 '
$ curl -sk -o /dev/null -w 'https %{http_code}\n' https://localhost:8000/
https 000
$ curl -s  -o /dev/null -w 'http  %{http_code}\n' http://localhost:8000/
http  000
$ echo | openssl s_client -connect localhost:8000 2>/dev/null | openssl x509 -noout -subject -issuer -enddate
Could not find certificate from <stdin>
```

### Environment
`splk-sa-01`, Splunk 10.6.2.5 under systemd (`enable boot-start -systemd-managed 1`), session 14. The block was pasted
into the shell in one go after enabling HTTPS (`lab_web_ssl`).

### Root cause
The pause was only a **comment** (`# wait ~20 s`), so the checks ran immediately after `systemctl restart` returned.
systemd marks `Splunkd` `active` when the process is started, not when splunkd listens: in the boot test the unit was
`active` at 10:16:02 and splunkd logged its first lines (ulimit) at 10:16:17. Nothing listened on 8000 yet, so `ss`
printed nothing and `curl`/`openssl` got no connection. Not an HTTPS problem.

### Fix
```
# splk-sa-01: wait for real
sudo systemctl restart Splunkd && sleep 30 && curl -sk -o /dev/null -w 'https %{http_code}\n' https://localhost:8000/
```

### Verification
Re-run a minute later: `active`, `LISTEN 0 128 0.0.0.0:8000 … splunkd`, `https 303`. The second restart (for
`lab_alert_email`) with `sleep 30` returned `https 303` on the first try.

### Lesson
`systemctl is-active` = "process started", not "splunkd ready". Pasted blocks run without pauses: put a real `sleep` (or
a retry loop on port 8089/8000) after a restart. TODO (phase 6): scripts wait for the port, not for the unit state.

### Sources
- Observed on `splk-sa-01` 2026-11-28 (session 14 journal).

## ISS-024: _internal timeline seemed to stop at 10:16: results paginated at 20 rows

- **Date:** 2026-11-28
- **Phase:** 2
- **Component:** Splunk Web (search, Statistics tab)
- **Status:** Resolved

### Symptom
An `_internal` search over `health.log` (IOWait color changes) and splunkd start lines showed rows from 11-27 and the
10:16 start on 11-28, then nothing, although `health.log` on disk had IOWait changes at 11:06–11:08 and there were
three more starts that morning. It looked as if `_internal` had stopped indexing.

### Environment
Splunk Web 10.6.2.5 on `splk-sa-01`, Search app, Statistics tab, default "Show: 20 Per Page". Session 14.

### Root cause
The result table was paginated: the copied output was exactly 20 rows, i.e. page 1. Later rows were on page 2.
Indexing was fine.

### Fix
```
index=_internal earliest=-60m
| stats count latest(_time) as latest by source
| eval latest=strftime(latest, "%H:%M:%S")
| sort - count
```
Latest events seconds old for `splunkd.log`, `health.log` and the other sources: indexing works. For long tables, set
"Show: 100 Per Page" or check the page count before reading the last row.

### Verification
41 sources with events in the last hour; `health.log` latest 11:13:09, `splunkd.log` 11:13:19 (search at 11:13).

### Lesson
Before concluding "data stopped", check the row count against the page size. A quick `stats latest(_time) by source`
is the fastest indexing health check.

### Sources
- Observed on `splk-sa-01` 2026-11-28 (session 14 journal).
