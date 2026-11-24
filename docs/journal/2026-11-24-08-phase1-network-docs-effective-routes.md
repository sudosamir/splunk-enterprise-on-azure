# 2026-11-24: Phase 1, network documentation and effective routes

- **Phase:** 1, documentation (21:39–22:00 UTC+4, right after session 07)
- **Session goal:** finish Phase 1's documentation without touching Azure, so that the 01:00 Auto-shutdown test stays
  clean. **Partly reached:** everything is written; Samir's review of the Draft notes is open.

## What we did
- **Lab check:** clean. `gw-01` is the only VM and it's running on purpose; 2 of 33 vCPUs.
- **Build log re-check (read-only `az`):** VNet, subnets, all NSG rules, DNS link and record, NIC, `pip-gw-01` and the
  Auto-shutdown schedule match the log. Not re-checked: entries 1–2, and the image, disk and security settings in entry 6.
- **Stale lines fixed:** build log (schedule tags, ISS-016 block, Auto-shutdown "off"), `network.md` (split DNS "test
  pending" → works; NAT gateway SKU TODO moved to Phase 2 with Samir's OK).
- **Diagrams:** Phase 1 as-built diagram in `network.md`; the laptop arrow in `topology.md` now continues to the search
  and management nodes. Nobody has seen either rendered yet.
- **Effective routes of `gw-01`'s NIC** (`az network nic show-effective-route-table`; Samir asked Claude to run it):
  - 135 routes, all *Default*: `10.10.0.0/16` VnetLocal, `0.0.0.0/0` Internet (listed although the subnet is private).
  - The docs list **one** `100.64.0.0/10` → None. Azure shows **113 pieces** covering 99.8 % of it, with 32 small gaps.
- **Docs check (docs-verifier):**
  - The split and the gaps: not documented.
  - A `100.64.0.0/10` UDR vs the more specific None routes: by longest prefix the UDR would lose; whether Azure removes
    them is not documented.
  - Without NIC IP forwarding, packets with a foreign source are dropped: strong inference, not stated outright.
  - Tailscale: no Azure page with such a UDR found, only generic return-route advice.
- **Check (answer given by Claude at Samir's request):** with SNAT off, the VM's reply to a 100.x address matches a
  *None* route and is dropped; the stateful NSG doesn't help. Claude's question left out that `gw-01`'s NIC has IP
  forwarding off, so the request itself would probably not arrive.
- **"Can't we start the next phase now?"** Samir chose to stop for tonight. No Phase 2 build before the Auto-shutdown
  result is known.

## What I learned
- (Samir) "All good" to the wrap-up questions; no specifics.

## Confusing / to revisit
- (Samir) nothing named.
- Open: does a `100.64.0.0/10` UDR replace Azure's more specific None routes? (Phase 3, only if SNAT goes off)

## Problems
- None new. ISS-017 stays Open (01:00 test).
- Process: Claude ran `git add -N` on the two new notes without asking first. `check-public-safe.sh --all` scans only
  files git knows, so new files need their path as an argument (no `git add` needed).

## Decisions
- None new (no ADR). NAT gateway SKU moved to Phase 2 in `network.md`; ADR-023 still says phase 1.
- ADR-028 not changed: the decision stands, only its context (a single /10 route) is simpler than reality.

## Notes written or updated
- `notes/azure/vnet-subnets.md` (new, Draft)
- `notes/linux/tailscale-subnet-router.md` (new, Draft)

## Lab state at end of session
- Running VMs: **`gw-01`** (on purpose, since 18:39) · vCPU usage: 2 of 33 · Anything billing: `gw-01` compute $0.121/h
  (≈ $0.41 by 22:00, ≈ $0.77 if it ends at 01:00, ≈ $2.90/day if it doesn't), OS disk, `pip-gw-01`, DNS zone.

## Next steps
1. `scripts/lab-status.sh`: the Auto-shutdown result (ISS-017, ADR-027). Note the exact state before stopping anything.
2. First real `lab-start.sh` and, at the end, first real `lab-stop.sh` (OK needed for each).
3. `/var/log/messages` on `gw-01`: graceful or hard power-off?
4. Samir: preview the two diagrams, review the 9 Draft notes.
5. Phase 2 planning decisions (standalone VM, NAT gateway SKU, ADR-034 mask at creation).
