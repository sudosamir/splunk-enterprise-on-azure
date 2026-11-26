# Runbook: add a Rocky Linux 9 VM to the lab

> Last run: `splk-sa-01`, 2026-11-26 (session 11; build log entries 9–10). Draft: Samir to review.

## Purpose
- Create a lab VM the same way every time: image, size, disks, NIC with static IP, tags, auto-shutdown, the ADR-034 mask
  via custom data. Then prove it with a first boot, a second boot and the Azure-side checks.
- Portal method (ADR-010). Every portal default that was wrong for us is marked ⚠️.

## Prerequisites
- Decided before you start: name, role tag, subnet and static IP (ADR-022, [`network.md`](../architecture/network.md)),
  size (ADR-026), disks (ADR-039 for Splunk nodes).
- Quota: check the phase budget in [`sizing.md`](../architecture/sizing.md). **Deallocated VMs count** (ISS-004).
  ```bash
  # laptop (WSL), read-only: regional and Dsv6/Dsv7 vCPU usage (values are strings: ISS-018)
  az vm list-usage --location germanywestcentral --subscription "Samir" \
    --query "[?localName=='Total Regional vCPUs' || contains(localName, 'Dsv6') || contains(localName, 'Dsv7')].{name:localName, current:currentValue, limit:limit}" -o table
  ```
- The target subnet has the NAT gateway (`snet-mgmt`, `snet-idx`, `snet-search`, `snet-ingest`; build log entry 8).
  Without it the VM has no outbound internet (private subnets, ADR-023).
- [`infra/azure/cloud-init/rocky9-baseline.yaml`](../../infra/azure/cloud-init/rocky9-baseline.yaml) is **ASCII-only**
  (ISS-019). Check before pasting:
  ```bash
  # laptop (WSL), read-only: must print nothing
  grep -nP '[^\x00-\x7F]' infra/azure/cloud-init/rocky9-baseline.yaml
  ```
- `gw-01` exists (it is started later, for SSH). Your lab SSH key `~/.ssh/splunk-lab.pub`.
- **Cost** (D2s_v6): $0.121/h from Create (the VM starts at once). OS disk ~$1.20/month, an E6 data disk $4.80/month,
  while they exist.

## 1. Create (portal)
Portal › Virtual machines › + Create › Azure virtual machine. Check the Subscription is **Samir**. The portal may open the
preview Create-VM experience; the tabs below are from it.

| Tab | Setting | Value |
|---|---|---|
| Basics | Subscription / Resource group | Samir / `rg-splunklab-gwc` |
| Basics | Name / Region | `<vm-name>` / (Europe) Germany West Central |
| Basics | Availability options | No infrastructure redundancy required |
| Basics | Security type | Trusted launch. ⚠️ Open **Configure security features**: Secure Boot **on**, vTPM **on**, integrity monitoring off (vTPM came back off once) |
| Basics | Image | See all images › `rocky` › **"Rocky Linux for x86_64 (AMD64) - Official"** (The Rocky Enterprise Software Foundation, Free) › **Rocky Linux 9 - x64 Gen 2**. ⚠️ The portal pre-selects Ubuntu; other "Rocky" cards charge software fees |
| Basics | Size / Spot | `Standard_D2s_v6` (or per ADR-026) / off |
| Basics | Authentication | SSH public key, `labadmin`, Use existing public key: contents of `~/.ssh/splunk-lab.pub` |
| Basics | Public inbound ports | **None** |
| Disks | OS disk | Image default size; type ⚠️ **Standard SSD (LRS)** (default Premium); Delete with VM on |
| Disks | Data disk (Splunk nodes) | Create and attach a new disk: `disk-<vm-name>-data`, Source None, Change size › Storage type ⚠️ **Standard SSD (LRS)** (default Premium) › size per ADR-039; ⚠️ **Delete disk with VM: tick** (default off) |
| Disks | Data disk row | LUN 0, ⚠️ **Host caching: None** (default Read/Write; ADR-039) |
| Networking | VNet / Subnet | `vnet-splunklab-gwc` / the VM's subnet |
| Networking | Public IP | ⚠️ **None** (the portal may propose a new one) |
| Networking | NIC network security group | None (the subnet has its NSG) |
| Networking | Delete NIC when VM is deleted | ⚠️ **tick** (default off without a public IP) |
| Networking | Load balancing | None |
| Management | Auto-shutdown | **Off here**; set it after Create (step 3). Everything else default/off |
| Monitoring | Boot diagnostics | Enable with managed storage account; the rest off |
| Advanced | Custom data (not User data) | The whole `rocky9-baseline.yaml`, **copied from the file in VS Code** (Ctrl+A, Ctrl+C), not from a chat window |
| Tags | owner / project / env / role | `samir` / `splunk-lab` / `lab` / `<role>`, each "All resources selected". Type carefully: no trailing spaces (ISS-010) |

Review + create:
- Expect the yellow "Unable to retrieve prices and legal terms": harmless (the `resf` terms are accepted on the
  subscription).
- ⚠️ A red **"Unable to validate. Deployment options are unavailable"** with Create greyed out means non-ASCII in the custom
  data (ISS-019). Fix the file, paste again; don't exit the wizard.
- Summary must show: vTPM Yes, `StandardSSD_LRS`, Data disks 1 (+ delete enabled), Public IP None, Delete NIC Enabled,
  **Cloud init: Yes**, NVMe.
- Screenshot, then **Create**.

## 2. Verify the VM (laptop WSL, read-only)
Queries print names only, never resource IDs (they contain the subscription ID).
```bash
# laptop (WSL), read-only: image, security, disks (caching!), tags
az vm show -d -g rg-splunklab-gwc -n <vm-name> --subscription "Samir" \
  --query "{power:powerState, privateIp:privateIps, publicIp:publicIps, size:hardwareProfile.vmSize, exactVersion:storageProfile.imageReference.exactVersion, diskController:storageProfile.diskControllerType, osDisk:storageProfile.osDisk.managedDisk.storageAccountType, dataDisks:storageProfile.dataDisks[].{name:name, lun:lun, caching:caching, type:managedDisk.storageAccountType, del:deleteOption}, security:securityProfile.{type:securityType, secureBoot:uefiSettings.secureBootEnabled, vTpm:uefiSettings.vTpmEnabled}, tags:tags}" -o json

# laptop (WSL), read-only: the NIC (subnet checked by name suffix, no ID printed)
az network nic list -g rg-splunklab-gwc --subscription "Samir" \
  --query "[?virtualMachine!=null && ends_with(virtualMachine.id, '/<vm-name>')].{name:name, ip:ipConfigurations[0].privateIPAddress, alloc:ipConfigurations[0].privateIPAllocationMethod, hasPip:ipConfigurations[0].publicIPAddress!=null, accel:enableAcceleratedNetworking, tags:tags}" -o json

# laptop (WSL), read-only: disk sizes, agent status, DNS record
az disk list -g rg-splunklab-gwc --subscription "Samir" --query "[?contains(name, '<vm-name>')].{name:name, sizeGB:diskSizeGB, tags:tags}" -o json
az vm get-instance-view -g rg-splunklab-gwc -n <vm-name> --subscription "Samir" \
  --query "{agent:instanceView.vmAgent.statuses[0].displayStatus, os:instanceView.osName, ver:instanceView.osVersion}" -o json
az network private-dns record-set a list -g rg-splunklab-gwc -z splunklab.internal --subscription "Samir" \
  --query "[].{name:name, ip:aRecords[0].ipv4Address, autoreg:isAutoRegistered}" -o table
```
**Expected:** VM running, exactVersion recorded, TrustedLaunch with Secure Boot and vTPM true, both disks
`StandardSSD_LRS`, data disk caching **None**, delete options Delete, no public IP, agent Ready, a DNS record with the
dynamic IP. Also check that existing resources kept their own tags (`az network vnet show ... --query tags.role`).

## 3. Auto-shutdown + its tags
1. Portal › `<vm-name>` › Operations › Auto-shutdown: On, **1:00:00 AM**, **(UTC+04:00) Baku**, notification Yes,
   ⚠️ **the same email as `gw-01`** (the blade pre-fills the tenant sign-in address, which may have no mailbox) › Save.
2. The blade has no tags field. Add them (MUTATING, free; Merge keeps the policy's `created-on`):
   ```bash
   # laptop (WSL), MUTATING: ADR-022 tags on the auto-shutdown schedule (the ID is looked up, never printed)
   az tag update --subscription "Samir" --operation Merge \
     --resource-id "$(az resource show --subscription "Samir" -g rg-splunklab-gwc -n shutdown-computevm-<vm-name> --resource-type Microsoft.DevTestLab/schedules --query id -o tsv)" \
     --tags owner=samir project=splunk-lab env=lab role=<role> \
     --query "properties.tags" -o json
   ```
3. Verify (read-only), comparing the email with `gw-01`'s without printing either:
   ```bash
   # laptop (WSL), read-only
   az resource show --subscription "Samir" -g rg-splunklab-gwc -n shutdown-computevm-<vm-name> --resource-type Microsoft.DevTestLab/schedules \
     --query "{status:properties.status, time:properties.dailyRecurrence.time, tz:properties.timeZoneId, notify:properties.notificationSettings.status}" -o json
   a=$(az resource show --subscription "Samir" -g rg-splunklab-gwc -n shutdown-computevm-<vm-name> --resource-type Microsoft.DevTestLab/schedules --query "properties.notificationSettings.emailRecipient" -o tsv)
   b=$(az resource show --subscription "Samir" -g rg-splunklab-gwc -n shutdown-computevm-gw-01 --resource-type Microsoft.DevTestLab/schedules --query "properties.notificationSettings.emailRecipient" -o tsv)
   [ -n "$a" ] && [ "$a" = "$b" ] && echo "same email as gw-01" || echo "DIFFERENT email from gw-01"
   ```
   **Expected:** `Enabled`, `0100`, `Azerbaijan Standard Time`, notification `Enabled`, "same email as gw-01".

## 4. SSH entry and first login
1. Start `gw-01` if it is deallocated (MUTATING, $0.121/h): `az vm start -g rg-splunklab-gwc -n gw-01 --subscription "Samir"`.
2. Add to `~/.ssh/config` (WSL), mirroring the `gw-01` block (ADR-035):
   ```
   Host <vm-name>
       HostName <vm-name>.splunklab.internal
       User labadmin
       IdentityFile ~/.ssh/splunk-lab
   ```
3. `ssh <vm-name>`. Compare the host key with the portal: `<vm-name>` › Help › Boot diagnostics › Serial log, search
   "SSH HOST KEY FINGERPRINTS".

## 5. First-boot checks: BEFORE any reboot
```bash
# <vm-name>, boot 1, BEFORE any reboot (ADR-038)
ls -lZ /etc/udev/rules.d/60-net.rules           # -> /dev/null, label udev_rules_t
cloud-init status --long                         # status: done, errors: []
sudo grep -i bootcmd /var/log/cloud-init.log     # "config-bootcmd ran successfully", frequency always
cloud-init --version
lsblk -f                                         # root layout; data disk nvme0n2 (no fs); no temp disk on Dsv6
ls -l /dev/disk/azure/ /dev/disk/azure/data/by-lun/   # data/by-lun/0 -> nvme0n2
ip -br addr                                      # eth0 = dynamic IP; eth1 (MANA VF) UP, no IP
curl -sI https://dl.rockylinux.org/pub/rocky/ | head -1   # HTTP 200 = outbound through the NAT gateway
```
If the mask is **missing**, do not reboot: fix it first ([ADR-034](../decisions.md), ISS-016).

## 6. Static IP = the second-boot test
1. Portal › `<vm-name>` › Networking › the NIC › Settings › IP configurations › ipconfig1 › Allocation **Static**,
   the planned IP › **Save** (Apply may stay greyed). The VM can stay running: **Azure restarts it by itself** to apply
   the change. That restart is the second boot.
2. Wait about 2 minutes, `ssh <vm-name>` (the DNS record follows the new IP), then:
   ```bash
   # <vm-name>, boot 2 (after the static IP change): ADR-034 + ADR-038 second-boot test
   uptime -s                                                    # a new boot time
   ip -br addr                                                  # eth0 = the static IP; eth1 UP, NO IP
   udevadm info /sys/class/net/eth1 | grep NM_UNMANAGED         # E: NM_UNMANAGED=1
   nmcli -t -f DEVICE,STATE device                              # eth0 connected, eth1 unmanaged
   ls -lZ /etc/udev/rules.d/60-net.rules                        # still -> /dev/null (re-created by bootcmd)
   sudo grep -c 'config-bootcmd ran successfully' /var/log/cloud-init.log   # 2
   ```
3. Azure side (read-only): agent Ready, NIC `Static` with the planned IP, DNS record = the planned IP (step 2 queries).

## 7. Finish
- Log the build log entry (settings + verification) and any new portal trap here.
- Splunk nodes continue with [`splunk-install-rocky.md`](splunk-install-rocky.md) (data disk first).
- End the session with `scripts/lab-stop.sh` ([`lab-start-stop.md`](lab-start-stop.md)). The new VM is picked up by its
  `project=splunk-lab` tag.

## Rollback
- Delete the VM (MUTATING, needs Samir's OK): with the delete options above, its NIC, OS disk and data disk go with it.
- TODO (phase 3): when `splk-sa-01` is retired (ADR-036), verify what else must be removed by hand (the auto-shutdown
  schedule? the DNS record?) and complete this section.

## Related
- ADRs: ADR-010, ADR-022, ADR-023, ADR-025, ADR-026, ADR-027, ADR-034, ADR-035, ADR-036, ADR-038, ADR-039
- Issues: ISS-004, ISS-010, ISS-016, ISS-018, ISS-019
- Build log: entries 6 (`gw-01`), 9–10 (`splk-sa-01`)
