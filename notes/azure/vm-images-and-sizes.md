# VM images and sizes

> Verified on: Azure (Germany West Central) / Rocky Linux 9, 2026-11-22 · Status: Reviewed

## What it is
- A Marketplace image is addressed by a **URN** `publisher:offer:sku:version`. `latest` resolves at deploy time.
- A **size** (e.g. D2s_v6) fixes vCPU/RAM, disk controller (SCSI/NVMe) and network adapter. It belongs to a
  **family** (Dsv6) with its own vCPU quota.
- Image and size must match: VM generation (Gen1/Gen2) and disk controller.

## Why it matters
- **Quota ≠ capacity**: a size can be `NotAvailableForSubscription` even with quota (ISS-012).
- End-of-Life or capacity-restricted series can stop deploying later. Pick **Current** series.
- An image without Gen2/NVMe support fails on v6/v7 sizes.

## How
Our choices: image `resf:rockylinux-x86_64:9-base` (ADR-025); sizes current generation only (ADR-026).

| | D2s_v6 | D2s_v7 |
|---|---|---|
| vCPU / RAM | 2 / 8 GiB (policy max) | 2 / 8 GiB |
| Lifecycle | Current | Current |
| Disk / temp disk | Gen2, NVMe / none | Gen2, NVMe only / none |
| Accelerated networking (MANA) | **Required** | Supported |
| Linux $/h (GWC, 2026-11-22) | 0.121 | 0.152 |
| Our roles | `gw-01`, `splk-sa-01`, indexers | search heads |

```bash
# laptop (WSL), read-only: walk the image tree (fast; never `az vm image list --all`, ISS-003)
az vm image list-publishers -l germanywestcentral --subscription "Samir" --query "[].name" -o tsv | grep -i -E 'rocky|resf|ciq'
az vm image list-offers -l germanywestcentral -p resf --subscription "Samir" -o table
az vm image list-skus -l germanywestcentral -p resf -f rockylinux-x86_64 --subscription "Samir" -o table
az vm image show -l germanywestcentral --urn resf:rockylinux-x86_64:9-base:latest --subscription "Samir" \
  --query "{gen:hyperVGeneration, features:features, plan:plan}"
# plan not null → Marketplace terms, accepted once per subscription (portal Create, or
# `az vm image terms accept`: a state change, Samir's OK first)

# laptop (WSL), read-only: can this subscription deploy the size? Restrictions must be None
az vm list-skus -l germanywestcentral --size Standard_D2s --all --subscription "Samir" -o table
# laptop (WSL), read-only: family and regional quota (deallocated VMs count too)
az vm list-usage -l germanywestcentral --subscription "Samir" -o table | grep -i -E 'regional|dsv6|dsv7'
```

## Gotchas
- `az vm list-skus` **without `--all`** silently hides sizes you can't deploy. With `--all`, read the Restrictions column.
- Lifecycle labels: *Current* → *End of Life* (has a retirement date) → retired. *Capacity-restricted*: deploys can
  fail despite quota. B-series v1 and Dsv3 are both End of Life and restricted (2026-11).
- RESF vs CIQ: Microsoft's Azure-endorsed Rocky publisher is **CIQ**; Rocky's own build is **RESF** (ours).
- v6/v7: **no temp disk**; disks are NVMe (`/dev/nvme0n1…`, not `/dev/sda`). MANA needs kernel
  ≥ `5.14.0-570.52.1.el9_6` (Rocky 9.6+); otherwise traffic falls back to the slower synthetic NIC.
- JMESPath in `--query` has no `to_lower()` (ISS-013): filter with `grep -i` after `-o tsv`.
- Policy caps every VM at 2 vCPU / 8 GiB: resizing can only move sideways (v6 ↔ v7), not up.

## Verify / troubleshoot
```bash
# laptop (WSL), read-only: which image version did the VM get? (record it in the build log)
az vm show -g rg-splunklab-gwc -n <vm-name> --subscription "Samir" --query storageProfile.imageReference.exactVersion -o tsv
# on the VM: agent and cloud-init present, MANA and NVMe working (ADR-025 first-boot checks)
rpm -q WALinuxAgent cloud-init azure-vm-utils
uname -r; lspci -nn | grep -i 00ba; lsmod | grep mana; lsblk
```

## Official docs
- Find Marketplace images / purchase plans: <https://learn.microsoft.com/en-us/azure/virtual-machines/linux/cli-ps-findimage>
- Rocky Linux options on Azure: <https://learn.microsoft.com/en-us/azure/virtual-machines/workloads/rocky-linux/rocky-linux-options>
- Retirements and capacity restrictions: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/retirements-and-capacity-restrictions>
- Size lifecycle overview: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/lifecycle/lifecycle-overview>
- Dsv6 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv6-series>
- Dsv7 series: <https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dsv7-series>
- Accelerated networking (MANA kernel table): <https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-overview>

## Related
- [`cost-and-budgets.md`](cost-and-budgets.md), [`docs/architecture/sizing.md`](../../docs/architecture/sizing.md)
- ADR-006, ADR-025, ADR-026 · ISS-003, ISS-012, ISS-013 · SPLK-1003: none (Azure foundations)
