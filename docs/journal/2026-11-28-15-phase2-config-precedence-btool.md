# 2026-11-28/29: Phase 2 `$SPLUNK_HOME` layout, config precedence and `btool`, done properly

- **Phase:** 2, roadmap items 5 (`$SPLUNK_HOME` layout, `splunkd.log`, `_internal`) and 6 (precedence, `btool`)
- **Session goal:** say which file wins for a setting before running `btool`, then prove it with `btool --debug`
  (prep file [`15-config-precedence.md`](../prep/phase-2/15-config-precedence.md)). **Reached.** Started the evening
  of 11-28, paused overnight at Samir's request, finished the morning of 11-29.

## What we did
- **Lab check:** both VMs running at session start (Samir had run `lab-start`), 4 of 33 vCPUs.
- **Warm-up** (3 questions on session 14, multiple choice): 3/3.
- **`$SPLUNK_HOME` tour** on `splk-sa-01` (as `splunk`, whose home is `/opt/splunk`):
  - Top level: `bin/` 908M, `etc/` 2.0G, `lib/` 960M, `opt/` 478M, `share/` 575M, `var/` 1.9G; plus the install
    manifest (checked at the first start: "All installed files intact").
  - `etc/` is big because of app **code**: `etc/apps/` 2.0G vs `etc/system/` 5.3M; all `.conf` files in 36 apps add
    up to 2.1M. `splunk-visual-exporter` alone is 1.3G (a bundled headless Chromium, `headless_shell` 337M).
  - Role folders `deployment-apps/`, `manager-apps/` (+ old `master-apps/`), `shcluster/` exist and are empty on a
    standalone; the repo's `splunk/` directories mirror them.
  - An app = `default/`, `local/`, `metadata/`, optional code (`bin/`, `appserver/`, …). `lab_web_ssl` on the host
    matches the repo (only `default/app.conf`, `default/web.conf`). `etc/system/` is built like an app, plus
    `README/` with the `.spec` files; 55 default `.conf` files.
  - `etc/system/local/`: `README` from the RPM (dated Nov 17, the package build), `migration.conf` + `server.conf`
    from the first start (11-27 15:54), and **`passwords.conf`, `restmap.conf`, `web.conf` rewritten by Splunk at
    16:34 on 11-28**, seconds after Splunkd became active (`ActiveEnterTimestamp` 16:33:37 UTC). VM clock is UTC.
  - `var/lib/splunk/`: index folders (`main` = `defaultdb/`, `_internal` = `_internaldb/`, `_audit` = `audit/`, …),
    `fishbucket/`, no `kvstore/` folder (10.6 backend). `var/` also has `packages/` and `vcs/` (unknown, parked).
  - `var/log/splunk/`: about 70 files; the admin set is `splunkd.log`, `metrics.log`, `audit.log`,
    `license_usage.log`, `health.log`, `splunkd_access.log`, `web_access.log`, `configuration_change.log`.
- **`splunkd.log` and `_internal`:** line anatomy (time, level, component, thread, message); 4,699 WARN/ERROR lines
  in the file; the same events in `_internal` grouped with `stats count by log_level, component` (3,694 in 24 h).
  Baseline noise parked for a health/monitoring session (see status "Later").
- **Precedence and `btool`:**
  - `btool inputs list 'monitor://$SPLUNK_HOME/var/log/splunk' --debug`: `system/default/inputs.conf` sends
    `var/log/splunk` to `_internal` and `configuration_change.log` to `_configtracker`. btool expanded `$SPLUNK_HOME`
    and listed every stanza starting with the argument (9 stanzas).
  - Merge per key seen on real config: `python_upgrade_readiness_app` stanzas take `disabled`/`index`/`sourcetype`
    from the app and `_rcvbuf`/`host` from `system/default`'s `[default]` stanza (checked in the raw file, lines
    17–20: `index = default`, `_rcvbuf = 1572864`, `host = $decideOnStartup`).
  - The three settings: `enableSplunkWebSSL = true` from `lab_web_ssl/default` (beats `system/default` false);
    `httpport = 8000` from `system/default` (nobody else sets it); `allowedDomainList = deny_all` from
    `lab_alert_email/default` (covers the empty value in `system/default`).
- **Experiment** (Samir's OK): throwaway app `lab_test` with `web.conf [settings] login_content` (key checked in the
  host's `web.conf.spec`: text/HTML, sanitized, no default).
  - `default/` → restart → login page shows "from lab_test/default".
  - `local/` added → btool switched at once, browser still "default" → restart → "from lab_test/local".
  - Samir's own test: renaming `local/web.conf` to `.bak` made btool fall back to `default/`; renaming back restored
    `local/`. Splunk reads only files named exactly `<type>.conf`.
  - `_configtracker` (`index=_configtracker "lab_test" | table _time data.path data.action`) logged every add, the
    rename as delete + add, and the cleanup deletes, within seconds, while splunkd was running.
  - Cleanup: `rm -r etc/apps/lab_test`, restart, login page without message; two delete events on record. The
    restart logged the browser out ("session has expired").
- **Note:** [`config-files-precedence.md`](../../notes/splunk/config-files-precedence.md) drafted; Samir answered the 3
  review questions (3/3) → Reviewed.

## What I learned
- (Samir) "Precedence finally clicked; btool vs restart."

## Confusing / to revisit
- (Samir) Nothing new.
- Learning method (Samir): the guess-style "predict" questions (folder sizes, who wrote a file) didn't work: "it's not
  a guess game". The tour itself was fine. What worked: picture first, Samir runs, Claude explains the output; Checks
  as a/b/c/d only on what was explained; a real change to watch (the `login_content` experiment).
- Open (Claude): which process makes the local "didn't send us any data" connections every minute; what calls the HEC
  connections endpoint every 5 min; `KVServiceClient`, `IntrospectionGenerator:resource_usage`,
  `HttpClientRequest`, `CalcFieldProcessor`, `SSLCommon` warnings; the yellow health icon; `var/packages/`,
  `var/vcs/`, `$SPLUNK_HOME/opt/`; whether Splunk rewrites `system/local` at *every* start (one data point);
  `_configtracker` docs (scope, delay); btool's prefix match in the docs.

## Problems
- None logged. The overnight pause left the VMs to auto-shutdown/`lab-stop` (both deallocated next morning).

## Decisions
- None (no ADR). Working-method change recorded in the mentoring rule: Checks are multiple choice a/b/c/d, only on
  what was explained (Samir, 2026-11-28).

## Notes written or updated
- New: [`notes/splunk/config-files-precedence.md`](../../notes/splunk/config-files-precedence.md) (Reviewed).
- `docs/exam/splk-1003-blueprint-map.md` section 3 linked and Covered; `docs/architecture/lab-map.md` first version.
- Screenshots: 7 in `screenshots/2026-11-28-15-phase2-config-precedence-btool/` (gitignored): `_internal` by
  component, login page from `default/`, still `default/` before the restart, from `local/`, `_configtracker` changes,
  login page after cleanup, cleanup deletes.

## Lab state at end of session
- Running VMs: see status (Samir runs `lab-stop`) · vCPU usage: 4 of 33 · Anything billing: NAT gateway + 2 public IPs,
  3 disks, DNS zone (fixed ≈ $48/month); compute ≈ 4 h on 11-28 + ≈ 1 h on 11-29 × 2 VMs ≈ $1.20

## Next steps
1. Session 16: CLI basics (closes roadmap item 5), then item 7: first custom index in a new `lab_indexes` app
   (prep file [`16-indexes.md`](../prep/phase-2/16-indexes.md)).
2. Cost analysis (overdue); ISS-020 `settings.local.json` cleanup; review the other Draft notes (3 questions each).
