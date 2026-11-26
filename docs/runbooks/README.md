# Runbooks

Step-by-step operational procedures, written once we have actually done them in the lab (no theoretical runbooks).
Each runbook states: purpose, prerequisites, exact steps (with host), verification, rollback, related ADRs/issues.

| Runbook | Purpose | Status |
|---|---|---|
| [`lab-start-stop.md`](lab-start-stop.md) | Start / deallocate the lab by tag; check nothing is left running | Done; stop also with `splk-sa-01` (2026-11-26) |
| [`add-a-vm.md`](add-a-vm.md) | Create a lab VM consistently (image, size, disks, NIC/static IP, tags, auto-shutdown, custom data) and prove it on boots 1–2 | Draft, from `splk-sa-01` (2026-11-26) |
| [`splunk-install-rocky.md`](splunk-install-rocky.md) | Install Splunk 10.6 on Rocky 9 (data disk, user, THP, ulimits, systemd boot-start) | Section 1 (data disk) done on `splk-sa-01` (2026-11-26); rest TODO (phase 2) |
| `add-forwarder.md` | Install a UF and attach it to the deployment server | TODO (phase 3) |
| `cluster-bundle-push.md` | Validate and push the manager-apps bundle | TODO (phase 4) |
| `peer-failure-drill.md` | Take a peer down, watch fixup, recover | TODO (phase 4) |
| `shc-deployer-push.md` | Push apps from the deployer to SHC members | TODO (phase 5) |
| `upgrade-splunk.md` | Upgrade procedure (cluster-aware) | TODO (phase 6) |
| `backup-restore.md` | Back up `etc/` and KV store; test restore | TODO (phase 6) |
| `rebuild-from-scratch.md` | Rebuild the lab (Terraform + repo apps) | TODO (phase 6) |
