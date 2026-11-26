# cloud-init custom data on Azure VMs

> Verified on: Azure, Rocky Linux 9.9 (cloud-init 24.4), 2026-11-26 · Status: Draft

## What it is
A file you give a VM **at creation** (portal: Advanced › Custom data; CLI: `--custom-data <file>`). Azure passes it
base64-encoded; cloud-init in the image reads it at first boot (`DataSourceAzure [seed=/dev/sr0]`) and acts on it.

## Why it matters
- It configures a VM before anyone logs in. Ours applies the ADR-034 mask (`60-net.rules -> /dev/null`) during boot 1,
  so the MANA VF survives boot 2 with no serial-console rescue (ADR-038, ISS-016).
- It can't be changed after creation (single VMs) and **isn't encrypted**: never put secrets in it.

## How
```yaml
#cloud-config
# infra/azure/cloud-init/rocky9-baseline.yaml (excerpt). The first line MUST be "#cloud-config".
bootcmd:
  - [ln, -sf, /dev/null, /etc/udev/rules.d/60-net.rules]
```
| Module | When | Use it for |
|---|---|---|
| `bootcmd` | early, **every boot** (frequency always) | idempotent fixes that must exist before later boots (our mask) |
| `runcmd` | once, late in boot 1 | one-time setup |
- Custom data ≠ **User data** (readable from IMDS, updatable; we don't use it).

## Gotchas
- **ASCII-only in the portal** (ISS-019): a `›` in a comment made the preview Create-VM wizard fail with "Unable to
  validate. Deployment options are unavailable" and grey out Create. Check before pasting:
  `grep -nP '[^\x00-\x7F]' <file>` must print nothing. Copy from the file in VS Code, not from chat.
- The CLI encodes the file itself and isn't affected.
- Provisioning can report success even if a script failed: always check on the VM (below).
- Docs are for cloud-init 26.x; Rocky 9.9 ships 24.4.

## Verify / troubleshoot
```bash
# on the VM, after the first boot, BEFORE any reboot
cloud-init status --long                         # status: done, errors: []
sudo grep -i bootcmd /var/log/cloud-init.log     # "config-bootcmd ran successfully", frequency always
ls -lZ /etc/udev/rules.d/60-net.rules            # -> /dev/null, udev_rules_t
sudo grep -c 'config-bootcmd ran successfully' /var/log/cloud-init.log   # = number of boots (bootcmd re-runs)
cloud-init --version
```
- Logs: `/var/log/cloud-init.log` (detail), `/var/log/cloud-init-output.log` (command output).

## Official docs
- Custom data: <https://learn.microsoft.com/en-us/azure/virtual-machines/custom-data>
- cloud-init on Azure: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/using-cloud-init>
- cloud-init modules: <https://docs.cloud-init.io/en/latest/reference/modules.html>

## Related
- [`accelerated-networking-mana.md`](accelerated-networking-mana.md), ADR-034, ADR-038, ISS-016, ISS-019,
  runbook [`add-a-vm.md`](../../docs/runbooks/add-a-vm.md)
