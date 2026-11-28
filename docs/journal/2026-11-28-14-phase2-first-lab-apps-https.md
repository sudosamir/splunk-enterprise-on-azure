# 2026-11-28: Phase 2 reboot test, first `lab_` apps (HTTPS, email deny), session routine changed

- **Phase:** 2, install item (reboot test) and config layering (roadmap items 4 and 6)
- **Session goal:** Splunk Web on HTTPS from the first `lab_` app, with `btool --debug` showing which file sets
  `enableSplunkWebSSL`. **Reached technically, not understood:** Samir copy-pasted most steps; config precedence and
  `btool` are redone properly in session 15 (prep file below).

## What we did
- **Lab check** (read-only): matched status (both VMs deallocated, 4 of 33 vCPUs). Samir started both (`lab-start`).
- **Docs first:** two docs-verifier runs on 10.6 pages: config file directories and precedence, app structure,
  HTTPS for Splunk Web, `btool`, then `default/` vs `local/` per push mechanism (deployer, agent management, cluster
  manager), Cloud vetting, base configs, where UI edits land.
- **Reboot test** (roadmap TODO closed):
  - Cold start from deallocated: boot 10:15:54, `opt-splunk.mount` 10:16:00, `Splunkd` 10:16:02 (mount first).
  - The journal is persistent on this image (`journalctl --list-boots` shows earlier boots).
  - Last night's `lab-stop` deallocate: systemd `Stopping` → splunkd `Interrupt signal received sent by PID 1` →
    `Deactivated successfully` in 9 s; splunkd.log `Shutdown complete in 3.403 seconds`. No `SIGKILL`.
  - Warm `systemctl reboot`: same clean pattern (9 s; `Shutdown complete in 4.186 seconds`), mount before Splunkd.
  - splunkd's own ulimit lines: open files 65536 (generated unit), user processes 16000 and file size unlimited (our
    drop-in), THP `never`/`never`.
  - systemd shows Splunkd `active` about 15 s before splunkd is ready (ulimit lines at 10:16:17).
- **Decisions:** ADR-047 (`splunk/apps/` for apps installed by hand; first app `lab_web_ssl`), ADR-048 (`lab_` apps
  ship settings in `default/`, no `local/` in the repo), ADR-049 (session prep files + phase progress table).
- **`etc` tour:** `etc/system/local/` holds `migration.conf passwords.conf README restmap.conf server.conf web.conf`,
  written by Splunk at first start. Its `web.conf` is all `[expose:tlPackage-…]` stanzas (10.x features: SCIM,
  agent management, postgres, SPL2/orchestrator), nothing in `[settings]`. Apps with a `local/`: `learned`,
  `splunk_instrumentation` (runtime-created).
- **`lab_web_ssl`:** `default/app.conf` (keys checked against the host's `app.conf.spec`) + `default/web.conf`
  `[settings] enableSplunkWebSSL = true`. Copied with `cp` (label `etc_t`), owned by `splunk`.
  - Before: `btool` → `system/default/web.conf enableSplunkWebSSL = false`.
  - After the copy, before the restart: `btool` → `apps/lab_web_ssl/default/web.conf … = true`, while
    `curl http://localhost:8000/` still answered `303`: btool reads the files, the running splunkd keeps what it loaded.
  - After the restart: first checks returned `000` (ISS-023), then `active`, `LISTEN … 8000`, `https 303`.
  - Certificate: `subject=CN=splk-sa-01, O=SplunkUser`, `issuer=… CN=SplunkCommonCA`, `notAfter=Nov 26 15:54:22 2029`
    (made at the first start). Browser: `NET::ERR_CERT_AUTHORITY_INVALID`; the short-name CN would also fail the
    FQDN check. Login over HTTPS works.
- **Bell message:** "Security risk warning: Found an empty value for 'allowedDomainList' in the alert_actions.conf
  configuration file …". The 10.6.2.5 spec offers `allow_all | deny_all | <comma-separated list>`; `deny_all` is meant
  for "nodes from which you don't want search results to be emailed". **`lab_alert_email`** = `[email]
  allowedDomainList = deny_all`; `btool` → our app (level 3), `btool check` clean, restart (`sleep 30`), bell empty.
- **Health report, IOWait red** (last session's open question): `health.conf` `[feature:iowait]` from
  `system/default`: average iowait over 3 min yellow 1 % / red 3 %, worst CPU 5/10 %, top-3 sum 7/15. `health.log` and
  an `_internal` search: every red came about 2 min after a start (11-27: 23 % after the first start, 13 % after the
  systemd start, red for about 20 min then); otherwise yellow blips at 1–2 %. The search looked cut off at 10:16:
  page 1 of 20 rows (ISS-024). Defaults kept.
- **Session routine** (Samir's request): phase progress table at start and end; a pre-read per session in
  `docs/prep/` (ADR-049). Skills, `CLAUDE.md` and the docs rule updated.

## What I learned
- (Samir) "Not much, it went too fast."

## Confusing / to revisit
- (Samir) Config file precedence and `btool` are confusing. **Session 15 redoes them** (`$SPLUNK_HOME` layout first,
  then the four levels, then `btool`, with predictions before each run).
- (Samir) The bell notification part was unclear (explained again in chat; recap in the session 15 prep file).
- Open (Claude):
  - What used the disk for about 20 min after the systemd start on 11-27 (first-day background work is a guess).
  - Whether today's reds (page 2 of the search) also follow the starts; not checked.
  - Which file the "Enable SSL" UI toggle or `splunk enable web-ssl` writes to (not in the docs).
  - Behavior of plain HTTP on the HTTPS port (not observed: the first try ran before splunkd was ready).
  - What the `[expose:tlPackage-…]` stanzas do exactly (web.conf spec on the host).

## Problems
- ISS-023: checks right after `systemctl restart Splunkd` returned `000`: splunkd not listening yet (resolved)
- ISS-024: `_internal` timeline seemed to stop at 10:16: results paginated at 20 rows (resolved)
- ISS-020 recurrence: an "always allow" click added `Edit(/.claude/skills/session-start/**)` to the committed
  `.claude/settings.json`; removed before the commit (Samir) (workaround)

## Decisions
- ADR-047: Directly installed apps: repo directory `splunk/apps/`
- ADR-048: `lab_` apps ship settings in `default/`; `local/` stays out of the repo
- ADR-049: Session prep files and a phase progress table at session start and end
- Not an ADR: `lab_alert_email` with `deny_all` (Samir chose to do it in this session; value from the 10.6.2.5 spec).
- Not an ADR (Samir, "no perfectionism, learning first"): learning habits in the mentoring rule ("Session shape"):
  warm-up recall, 3-question note reviews, understand before deciding, SPL as the bridge, break-and-fix, security angle,
  exam practice, lab map, diagrams. Prep file 15 got diagrams and a security angle.

## Notes written or updated
- No note: the config-precedence note waits until Samir understands it (after session 15).
- Config as code: `splunk/apps/lab_web_ssl/`, `splunk/apps/lab_alert_email/`.
- Prep: [`docs/prep/phase-2/15-config-precedence.md`](../prep/phase-2/15-config-precedence.md) (first prep file).
- Screenshots: 7 in `screenshots/2026-11-28-14-phase2-first-lab-apps-https/` (gitignored): certificate warning,
  HTTPS login page, bell message, health report red and IOWait, bell empty and health green, `_internal` by source.
- Memory (Claude): one concept per turn, real `sleep` instead of `# wait`, don't move on until Samir can explain the
  last step.

## Lab state at end of session
- Running VMs: none (`lab-stop` by Samir; see status) · vCPU usage: 4 of 33 · Anything billing: NAT gateway + 2 public
  IPs, 3 disks, DNS zone (fixed ≈ $48/month); compute this session ≈ 1.2 h × 2 VMs ≈ $0.30

## Next steps
1. Session 15: `$SPLUNK_HOME` layout, config precedence and `btool`, done properly (prep file).
2. Then: runbook section "install a `lab_` app"; lookup note on precedence/`btool` once understood.
3. Cost analysis (overdue since 2026-11-28); ISS-020 `settings.local.json` cleanup.
