# 2026-11-27: Phase 2 Splunk 10.6 install on `splk-sa-01`, port 8000 through NSG and firewalld

- **Phase:** 2, install (roadmap item 4)
- **Session goal:** Splunk 10.6 installed on `splk-sa-01`, running under systemd as `splunk`, Splunk Web reachable at
  `http://splk-sa-01.splunklab.internal:8000` through Tailscale. **Reached.**

## What we did
- **Lab check** (read-only): matched status. Samir started both VMs (`lab-start`).
- **Docs first:** two docs-verifier runs, one on the 10.6 install pages (RPM, checksum/GPG, `user-seed.conf`, first
  start, systemd, ports, Splunk Web HTTPS default), one on the firewalld docs (service files, reload, zone target,
  `--set-log-denied`, `--check-config`). Gaps the docs left open were settled on the host.
- **Download and verify:** 10.6.2.5 RPM (1.8 GB, ~43 MB/s through the NAT gateway); SHA-512 `OK` (Splunk's
  `.sha512` is OpenSSL format); Splunk's GPG key `b3cd4420` (RSA-4096, 2018, no expiry) imported, `rpm -Kv`
  `NOKEY` → `OK`.
- **RPM scripts** (`rpm -qp --scripts`, 853 lines): preinstall reuses an existing `splunk` user/group (`id` /
  `getent` checks); postinstall chowns `$SPLUNK_HOME` to `splunk:splunk`. The planned `chown -R` became a check.
- **Install:** `rpm -ivh`, ~5 GB in `/opt/splunk`, everything `splunk:splunk`. Harmless postinstall error about
  `lib/python3.7` (10.6 ships Python 3.13). `%{SIZE}` is `(none)` above 4 GiB (`%{LONGSIZE}`).
- **Admin seed:** `hash-passwd` inside a `sudo -iu splunk` shell with `read -rs` (no password in history or the sudo
  log), `user-seed.conf` 0600. Samir posted the chosen password in chat and kept it after Claude flagged it (exposed,
  weak); rotation moved to Phase 6.
- **First start by hand** as `splunk` (`--accept-license --answer-yes --no-prompt`): certificates, manifest check
  "All installed files intact". Splunk deleted `user-seed.conf` and `ftr`.
- **`ss -tlnp`:** 8000/8089 on `0.0.0.0`; **postgres on `0.0.0.0:5432`** (storage sidecar); about 20 sidecar ports on
  localhost; nothing on 8191; `rpcbind` 111 from the image.
- **systemd:** stop → `enable boot-start -systemd-managed 1 -user splunk -group splunk` (no prompts) → ADR-040 drop-in
  → `daemon-reload` → `systemctl start`. `Requires=` includes `opt-splunk.mount`; `/proc/<pid>/limits` 65536 / 16000 /
  unlimited. Generated unit: `Restart=always`, `KillSignal=SIGINT`, `TimeoutStopSec=360`, `MemoryMax` = all RAM.
- **Port 8000, one layer at a time:** with `--set-log-denied=unicast`:
  - Before the NSG rule: browser timeout, no firewalld log line (the NSG dropped it).
  - After `Allow-SplunkWeb-From-Gw` (priority 120): `filter_IN_public_REJECT … SRC=10.10.5.10 … DPT=8000 … SYN`, but
    the browser still timed out (SYN backoff 1/2/4 s: the ICMP reject doesn't come back through `gw-01`).
  - firewalld `splunk-web` service (ADR-045): first attempt failed (**ISS-022**), fixed; login page, then login by FQDN.
- **KV store:** `ready`; `port`/`storageEngine` deprecated; served by `kvstore-pdl` on a localhost port.
- **Health report:** red at first, green later; Workload Management grey (not configured).
- **Ping from WSL** with firewalld running: replies, `ttl=62` (ICMP row in `network.md` settled).
- **Auto-shutdown** deallocated both VMs at 21:02 UTC (01:02 local). Samir restarted them at 02:17 local for the last
  checks, then `lab-stop` (activity log).
- **Docs:** runbook sections 3–4, `network.md`, build log entry 11, ADR-044 pointers, reading list (14 rows added or
  updated), roadmap (3 items ticked), blueprint map row 1.

## What I learned
- (Samir) RPM scripts, and installing Splunk in a better way: best practice.

## Confusing / to revisit
- (Samir) All good.
- Open (Claude):
  - What the health report's red state was right after the start (it cleared before we looked).
  - The unread message (bell) in Splunk Web.
  - 10.6 KV store backend (`type : Pdl`): Postgres? And whether postgres on `0.0.0.0:5432` can bind to localhost.
  - `az monitor activity-log list`: the window from 14:00 UTC (`--max-events 500`) returned 15 events, the window
    from 20:00 UTC alone 30. Without `--max-events`, only the earliest events came back. Cause unknown; narrow the
    time window when reading it.
  - Why `ttl=62` from WSL vs `TTL=63` from Windows (likely WSL2's own network hop; not verified).

## Problems
- ISS-022: firewalld `INVALID_SERVICE` not well-formed: a double hyphen inside an XML comment (resolved)
- ISS-020: "always allow" rewrites of `.claude/settings.json`: the `xmllint` rule and two `echo` rules (kept by
  Samir); the screenshot command with the session GUID (removed: the leak check blocked it) (workaround)

## Decisions
- ADR-045: firewalld: one custom service file per Splunk port role
- ADR-046: Splunk Web: HTTP for the first login, HTTPS as the first `lab_` app
- Not ADRs (Samir): keep the lab admin password (rotate in Phase 6); keep `temp/` as a gitignored scratch folder.

## Notes written or updated
- New (Draft): `notes/splunk/install-and-first-start.md`. Updated: `notes/linux/firewalld.md`,
  `notes/linux/splunk-os-prep.md`.
- Config as code: `splunk/install/firewalld/splunk-web.xml`.
- Screenshots: 7 in `screenshots/2026-11-27-13-phase2-splunk-install/` (gitignored): timeouts before/after the NSG
  rule, the NSG rule, the REJECT log, login page, first home page, health report.

## Lab state at end of session
- Running VMs: none (`gw-01`, `splk-sa-01` deallocated, checked) · vCPU usage: 4 of 33 · Anything billing: NAT gateway
  + 2 public IPs, 3 disks, DNS zone (fixed ≈ $48/month); compute this session ≈ 5.7 h × 2 VMs ≈ $1.40

## Next steps
1. Samir reviews the drafts (7 notes, 2 runbooks).
2. Reboot test with Splunk installed; read the bell message.
3. First `lab_` app (HTTPS, ADR-046) with the app-layout and `default/`/`local/` ADR; config layering and `btool`.
4. Cost analysis (due now); ISS-020 `settings.local.json` cleanup.
