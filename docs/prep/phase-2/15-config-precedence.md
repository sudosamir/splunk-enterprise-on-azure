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
**Which copy wins:** the real folders on `splk-sa-01` (session 14), numbered from ① = wins over everything to
⑥ = loses to everything. Other apps and folders are left out.
```mermaid
flowchart TD
    H["$SPLUNK_HOME = /opt/splunk"] --> E["etc/"]
    E --> S["system/"]
    E --> A["apps/"]
    S --> SL["① system/local"]
    S --> SD["⑥ system/default"]
    A --> LA["learned/"]
    A --> SI["splunk_instrumentation/"]
    A --> AE["lab_alert_email/"]
    A --> WS["lab_web_ssl/"]
    LA --> LAL["② learned/local"]
    SI --> SIL["③ splunk_instrumentation/local"]
    AE --> AED["④ lab_alert_email/default"]
    WS --> WSD["⑤ lab_web_ssl/default"]
    classDef loc fill:#f6c177,color:#000,stroke:#b07a1e
    classDef dflt fill:#9ccfa0,color:#000,stroke:#3f7d45
    class SL,LAL,SIL loc
    class SD,AED,WSD dflt
```
- Order: `system/local` → every app's `local/` → every app's `default/` → `system/default`.
- Same level, two apps: the app name that sorts first wins (ASCII: `lab_alert_email` before `lab_web_ssl` before
  `learned`). **Uppercase sorts before lowercase**, so a future `Splunk_TA_nix/default` would beat our `lab_` apps.

**Merged per setting:** the three `web.conf` files on `splk-sa-01` and what Splunk makes of them.
```mermaid
flowchart LR
    F1["① system/local/web.conf<br/>[expose:...] stanzas only<br/>(written by Splunk at first start)"]
    F5["⑤ lab_web_ssl/default/web.conf<br/>[settings]<br/>enableSplunkWebSSL = true"]
    F6["⑥ system/default/web.conf<br/>[settings]<br/>enableSplunkWebSSL = false<br/>httpport = 8000"]
    R["What Splunk uses (btool --debug)<br/>[settings] enableSplunkWebSSL = true ← ⑤<br/>[settings] httpport = 8000 ← ⑥<br/>[expose:...] stanzas ← ①"]
    F1 --> R
    F5 --> R
    F6 --> R
    classDef loc fill:#f6c177,color:#000,stroke:#b07a1e
    classDef dflt fill:#9ccfa0,color:#000,stroke:#3f7d45
    classDef res fill:#a6c8ff,color:#000,stroke:#3a6db3
    class F1 loc
    class F5,F6 dflt
    class R res
```
- ① is the highest level but doesn't contain `enableSplunkWebSSL`, so it has no say on that setting.
- ⑤ and ⑥ both set it; ⑤ is higher, so `true` wins. Only ⑥ sets `httpport`, so `8000` comes from ⑥.
- Splunk reads the files when it **starts**. After a change: restart (some files can be reloaded instead).
- **btool** does the same merge on paper and prints the result. `--debug` adds the file each line came from. It reads
  the files on disk, so it shows what Splunk *will* use after a restart.
- Searches, dashboards and other knowledge objects follow a different order (app/user context): a later topic.

**Security angle:** a file in `etc/system/local` silently beats every app, so a careless or malicious change there
overrides what's in git. `btool --debug` shows which file wins; the `_configtracker` index records `.conf` changes
(we'll search it in the session).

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
- Do the second diagram yourself for `alert_actions.conf`: `system/default` has `[email] allowedDomainList =` (empty),
  `lab_alert_email/default` has `allowedDomainList = deny_all`. Which number is each file, and what does Splunk use?
- You change a `.conf` file and `btool` shows the new value at once, but Splunk Web behaves the old way. Why?

## Read first (official docs)
- [Configuration file directories (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-directories):
  the folders above (verified 2026-11-28, 10.6)
- [Configuration file precedence (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/admin-manual/10.6/administer-splunk-enterprise-with-configuration-files/configuration-file-precedence):
  the four levels and the app name rule (verified 2026-11-28, 10.6)
- [Use btool to troubleshoot configurations (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/troubleshoot/10.6/first-steps/use-btool-to-troubleshoot-configurations):
  what btool shows and its limits (verified 2026-11-28, 10.6)
