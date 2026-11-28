# Session 15 prep: $SPLUNK_HOME layout, config precedence and btool

- **Phase:** 2 · **Roadmap items:** 5 (`$SPLUNK_HOME` layout, `splunkd.log`, `_internal`) and 6 (config file layering
  & precedence, `btool --debug`) · **SPLK-1003 blueprint:** 1 Splunk Admin Basics, 3 Splunk Configuration Files
- **Goal (done when):** you can say which file wins for a setting **before** running `btool`, and then prove it with
  `btool --debug`. Three predictions, three correct.
- **Lab:** `gw-01` + `splk-sa-01` (≈ $0.24/h while both run)
- **Written:** 2026-11-28 (end of session 14) · **Updated:** not yet

## Theory in 5 minutes
Where things live on the server:
```
/opt/splunk/                      = $SPLUNK_HOME
├── bin/splunk                    the CLI (btool is "splunk btool ...")
├── etc/                          ALL configuration (.conf files)
│   ├── system/default/           Splunk's built-in defaults: never edit
│   ├── system/local/             server-wide changes (Splunk itself wrote some at first start)
│   ├── apps/<app>/default/       settings an app ships with  ← our lab_ apps (ADR-048)
│   ├── apps/<app>/local/         changes made later in the UI or CLI
│   └── users/                    per-user settings (later topic)
└── var/
    ├── log/splunk/               Splunk's own logs (splunkd.log, health.log, ...) → index _internal
    └── lib/splunk/               the indexes (your data)
```
Which copy wins when the same setting appears twice (server-wide settings such as `web.conf`):

| Level | Folder | Wins over |
|---|---|---|
| 1 (highest) | `etc/system/local` | everything below |
| 2 | `etc/apps/*/local` | levels 3 and 4 |
| 3 | `etc/apps/*/default` | level 4 |
| 4 (lowest) | `etc/system/default` | nothing |

- Splunk reads **every** copy of a file (all `web.conf` files) and merges them into one result.
- The merge is **per setting**: a file only wins for the settings it actually contains.
- Two apps on the same level: the app name that sorts first wins (uppercase before lowercase).
- Splunk reads the files when it **starts**. After a change: restart (some files can be reloaded instead).
- **btool** does the same merge on paper and prints the result. `--debug` adds the file each line came from. It reads
  the files on disk, so it shows what Splunk *will* use after a restart.
- Searches, dashboards and other knowledge objects follow a different order (app/user context): a later topic.

**Last session's two apps, in one line each:** `lab_web_ssl` turns HTTPS on for Splunk Web (`web.conf`);
`lab_alert_email` stops Splunk from emailing search results (`alert_actions.conf`, `deny_all`). That removed the bell
warning "empty allowedDomainList".

## Words to know
| Term | Meaning |
|---|---|
| `.conf` file | Text file of settings: `[stanza]` lines, then `key = value` lines |
| stanza | A `[section]` in a `.conf` file, e.g. `[settings]` in `web.conf` |
| app | A folder in `etc/apps/` with its own `default/` and `local/` |
| precedence | The rule that decides which file wins when two set the same key |
| btool | `splunk btool <file> list --debug`: the merged result and where each value comes from |
| `_internal` | The index that holds Splunk's own logs from `var/log/splunk/` |

## Plan: what we'll do and how
1. **Recap without commands** (5 min): the two apps from session 14, in your words.
2. **Tour `$SPLUNK_HOME`** on `splk-sa-01`: `bin/`, `etc/`, `var/log/splunk/`: what lives where.
3. **Predict, then check:** for 3 settings (`enableSplunkWebSSL`, `httpport`, `allowedDomainList`) you say the level
   and file first, then `btool --debug` confirms or corrects it.
4. **One small experiment:** the same harmless setting in two places, to watch the winner change in `btool` and
   after a restart. The setting is picked from the spec in the session, and the experiment is removed afterwards.
5. **Splunk's own logs:** `splunkd.log` on disk vs the same events in `_internal`.
6. **Lookup note together:** `notes/splunk/config-files-precedence.md`, then you review it.

## Think about before we start
- `etc/system/local/web.conf` exists, and so does `etc/apps/lab_web_ssl/default/web.conf`. Why does our app still
  decide `enableSplunkWebSSL`?
- You change a `.conf` file and `btool` shows the new value at once, but Splunk Web behaves the old way. Why?

## Read first (official docs)
- [Configuration file directories (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-directories):
  the folders above (verified 2026-11-28, 10.6)
- [Configuration file precedence (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-precedence):
  the four levels and the app name rule (verified 2026-11-28, 10.6)
- [Use btool to troubleshoot configurations (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/troubleshoot/10.6/first-steps/use-btool-to-troubleshoot-configurations):
  what btool shows and its limits (verified 2026-11-28, 10.6)
