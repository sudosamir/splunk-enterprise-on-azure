---
paths:
  - "infra/**"
  - "scripts/**"
---

# Azure infrastructure conventions

## Always
- **`--subscription "Samir"`** on every az command, even read-only ones. In the portal, check the Subscription
  filter (ISS-001, ISS-007).
- Region **`germanywestcentral`**. One resource group for the lab: `rg-splunklab-gwc` (ADR-022).
- Tags on every resource: `owner=samir`, `project=splunk-lab`, `env=lab`, `role=<role>` (ADR-022; non-VM: `shared` for the RG, `network` for network resources).
  Azure policy also adds a `created-on` tag automatically.
- Names follow Microsoft Cloud Adoption Framework abbreviations (`rg-`, `vnet-`, `snet-`, `nsg-`, `vm`, ...).
  Hostname = Azure VM name.
- Check `--help` for the installed az CLI version before using unfamiliar flags (ISS-002).

## Policy limits (deny = the deployment fails)
- VM sizes allowed: `standard_b1s, standard_b1ms, standard_b2s, standard_b2ms, standard_d2s_v3, standard_b1ls,
  standard_d2s_v5, standard_d2as_v5, standard_d2s_v6, standard_d2s_v7`. Max 2 vCPU / 8 GB.
  D2s_v5 / D2as_v5 families have **0 quota**, so they are unusable.
- **Standard SSD only** (Premium blocked / auto-converted). OS disk deletes with the VM.
- **VPN Gateway denied**; Defender paid plans and DDoS plans denied.
- Details: [docs/azure-environment.md](../../docs/azure-environment.md).

## Quota & cost
- Regional 33 vCPUs; families (Dsv6, Dsv7, BS, DSv3, ...) 10 each.
- **Deallocated VMs still count** toward quota (ISS-004).
- Before creating anything, check the phase quota budget in [docs/architecture/sizing.md](../../docs/architecture/sizing.md).
- Compute bills while running. Disks and public IPs bill while they exist. Deallocate (`az vm deallocate`, not just
  an OS shutdown) at the end of every session.
- **Any create/update/delete/start/stop/deallocate needs Samir's explicit OK each time**, with the cost impact stated.

## Documentation
- Portal phase: every setting chosen goes into `infra/azure/portal-build-log.md` (it becomes the Terraform spec).
- az CLI snippets go into `infra/azure/cli/` with a header comment: purpose, read-only or mutating, expected output.
- Scripts in `scripts/`:
  - `set -euo pipefail`
  - select VMs **by tag** (`project=splunk-lab`)
  - print what they will do before doing it
  - never hard-code IDs or public IPs
- Terraform (Phase 6): state and `*.tfvars` never committed; `*.tfvars.example` only.
