<!--
Lookup-card template for notes/<area>/<topic>.md (area = splunk | azure | linux).
A note is a lookup card, not an essay: short sections, commands and file paths first.
Claude drafts; Samir reviews and edits. Add/refresh the row in notes/README.md.
-->

# <Topic>

> Verified on: Splunk 10.6 / Rocky Linux 9 / Azure (as applicable), YYYY-MM-DD · Status: Draft | Reviewed

## What it is
<2–3 lines.>

## Why it matters
<1–3 bullets: what breaks or what you gain.>

## How
```ini
# $SPLUNK_HOME/etc/apps/<app>/local/<file>.conf
[stanza]
setting = value
```
```bash
# commands, with the host they run on
```

## Gotchas
- <precedence traps, version differences (9.x course vs 10.6), defaults that surprise>

## Verify / troubleshoot
```bash
$SPLUNK_HOME/bin/splunk btool <conf> list --debug <stanza>
```
- Logs: `$SPLUNK_HOME/var/log/splunk/splunkd.log`
- Search: `index=_internal ...`

## Official docs
- <Doc title>: <URL>

## Related
- <notes/...>, <ADR-0XX>, SPLK-1003 blueprint section <n>
