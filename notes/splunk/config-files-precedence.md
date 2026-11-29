# Config files: `$SPLUNK_HOME` layout, precedence, `btool`

> Verified on: Splunk 10.6.2.5 / Rocky Linux 9.9, 2026-11-29 (session 15, `splk-sa-01`) · Status: Reviewed (Samir, 3/3 review questions, 2026-11-29)

## What it is
Splunk's settings are `.conf` files (`[stanza]` lines, then `key = value` lines) spread over many folders in `etc/`.
At start, splunkd merges all files of one type (all `web.conf`, all `inputs.conf`, …) into one effective config.
**Precedence** decides which file wins, **key by key**. `btool` does the same merge from the files on disk and prints it.

## Why it matters
- Every lab change (indexes, inputs, parsing) is a `.conf` file in an app. When a value isn't what you expect,
  precedence is usually why.
- A file at a higher level silently beats what git ships in our apps' `default/` (ADR-048).
- A change applies at the next **restart** (some files can be reloaded instead), not when you save the file.

## Layout (the parts that matter)
```
/opt/splunk                       = $SPLUNK_HOME (also the splunk user's home: ~)
├── bin/splunk                    the CLI; btool = "splunk btool ..."
├── etc/
│   ├── system/default/           55 built-in .conf files: never edit
│   ├── system/local/             server-wide changes; Splunk also writes here itself
│   ├── system/README/            *.conf.spec: every valid key, for this exact version
│   ├── apps/<app>/default/       what an app ships   ← our lab_ apps
│   ├── apps/<app>/local/         later changes (UI, CLI)
│   └── deployment-apps/, manager-apps/, shcluster/   DS / CM / Deployer folders (empty on a standalone)
└── var/
    ├── log/splunk/               splunkd.log & co. → index _internal
    └── lib/splunk/               indexes: main = defaultdb/, _internal = _internaldb/, _audit = audit/
```
`etc/` is about 2 GB, but the `.conf` files in all apps are only about 2 MB: the rest is app code (e.g. a bundled
headless Chromium in `splunk-visual-exporter`).

## Precedence (global context: inputs, indexes, server and web settings)
| Level | Folder | Note |
|---|---|---|
| 1 (wins) | `etc/system/local/` | Splunk writes some files here at start (see Gotchas) |
| 2 | `etc/apps/*/local/` | where UI/CLI edits land |
| 3 | `etc/apps/*/default/` | our `lab_` apps |
| 4 (loses) | `etc/system/default/` | built-in values |

- **Per key, not per file.** A file only competes for the keys it contains. One stanza can mix keys from several files.
- **`[default]` stanza:** fills every key a stanza doesn't set itself. A stanza's own key beats `[default]`.
- **An empty value counts as set** (`allowedDomainList =` in `system/default` is a value, not a gap).
- **Same level, two apps:** the folder name that sorts first (ASCII) wins. Uppercase sorts before lowercase, so a
  `Splunk_TA_x/default` beats `lab_x/default`.
- Searches and other knowledge objects use a different order (app/user context): separate topic.

Seen in the lab (`web.conf`, stanza `[settings]`):
| Key | Set in | Winner |
|---|---|---|
| `enableSplunkWebSSL` | `lab_web_ssl/default` = `true`, `system/default` = `false` | `true` (level 3 beats 4) |
| `httpport` | only `system/default` = `8000` | `8000` (level 4: nobody else sets it) |

## How
```bash
# splk-sa-01, as splunk: merged stanza, each line prefixed with the file that won
/opt/splunk/bin/splunk btool web list settings --debug | grep -E 'enableSplunkWebSSL|httpport'
/opt/splunk/bin/splunk btool alert_actions list email --debug | grep allowedDomainList
/opt/splunk/bin/splunk btool inputs list 'monitor://$SPLUNK_HOME/var/log/splunk' --debug   # single quotes!

# splk-sa-01, as splunk: is the key valid in this version? (no output = not a key here)
grep -n -A8 '^login_content' /opt/splunk/etc/system/README/web.conf.spec
```

## Gotchas
- **btool reads the disk; splunkd uses what it loaded at start.** After a change, btool shows the new value at once,
  but Splunk behaves the old way until the restart (lab: `login_content` in `lab_test/local/`).
- btool prints **only the winner** per key; `--debug` adds its file. The losing values are not shown.
- `btool <conf> list <stanza>` matches **every stanza that starts with** that text, and shows `$SPLUNK_HOME` expanded
  (`/opt/splunk`).
- Splunk reads only files named exactly `<type>.conf`: `web.conf.bak` is ignored (handy to switch a file off).
- **Splunk writes to `system/local` itself:** at first start (`server.conf`, `migration.conf`), and in 10.6.2.5 it
  rewrote `passwords.conf`, `restmap.conf`, `web.conf` seconds after a later start. Level 1 is not only human changes.
- **9.x vs 10.6.2.5:** no `system/local/inputs.conf` after install; `host = $decideOnStartup` comes from
  `system/default/inputs.conf` `[default]`.
- `[blacklist:$SPLUNK_HOME/etc/auth]` and `[blacklist:$SPLUNK_HOME/etc/passwd]` in `system/default/inputs.conf`: no
  input can index Splunk's keys or password hashes.

## Verify / troubleshoot
```bash
# splk-sa-01, as splunk
/opt/splunk/bin/splunk btool check                         # keys that aren't in the spec, typos
find /opt/splunk/etc/apps/lab_* -path '*/local/*'          # drift check: must print nothing
tail -5 /opt/splunk/var/log/splunk/splunkd.log             # date, level, component, message
```
```spl
index=_internal source=*splunkd.log* (log_level=WARN OR log_level=ERROR)
| stats count by log_level, component | sort - count

index=_configtracker "lab_test" | table _time data.path data.action | sort _time
```
- Lots of WARN/ERROR in `splunkd.log` is normal; group by component and look for what is **new** after a change.
- `_configtracker` logged every `.conf` add/delete within seconds, hand edits and renames included (observed).
- **Security angle:** alert on `_configtracker` events for `etc/system/local/` and any `local/` folder: that's where a
  change silently beats git.

## Official docs
- Configuration file directories (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-directories>
- Configuration file precedence (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-precedence>
- Use btool to troubleshoot configurations (10.6): <https://help.splunk.com/en/splunk-enterprise/administer/troubleshoot/10.6/first-steps/use-btool-to-troubleshoot-configurations>

## Related
- [`install-and-first-start.md`](install-and-first-start.md) · ADR-047 (`splunk/apps/`), ADR-048 (`default/`, no
  `local/`) · ISS-023 · `.claude/rules/splunk-config.md` · SPLK-1003 blueprint sections 3 (Configuration Files) and 1
  (Admin Basics: layout)
