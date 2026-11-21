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
