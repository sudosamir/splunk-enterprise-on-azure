# Session 16 prep: CLI basics, then our first custom index

- **Phase:** 2 · **Roadmap items:** 5 (CLI basics, the part left) and 7 (indexes: create in an app, bucket lifecycle,
  retention, size limits) · **SPLK-1003 blueprint:** 1 Splunk Admin Basics, 4 Splunk Indexes
- **Goal (done when):** a new index from our own app `lab_indexes` holds a test event, you can show its bucket folder
  on disk, and you can say from `btool` which settings decide how big it gets and when its data is deleted.
- **Lab:** `gw-01` + `splk-sa-01` (≈ $0.24/h while both run)
- **Written:** 2026-11-29 (end of session 15) · **Updated:** not yet

## Theory in 5 minutes
An index is a folder of **buckets**. A bucket is a folder of events (raw data + index files) for one time range.
Buckets move through stages as they age:
```mermaid
flowchart LR
    E["new events"] --> H["hot<br/>db/hot_v1_*<br/>being written"]
    H -->|"full, or at restart"| W["warm<br/>db/db_newest_oldest_id<br/>read-only"]
    W -->|"too many warm buckets"| C["cold<br/>colddb/"]
    C -->|"older than frozenTimePeriodInSecs<br/>or index bigger than maxTotalDataSizeMB"| F["frozen<br/>deleted by default"]
    F -.->|"restored by hand from an archive"| T["thawed<br/>thaweddb/"]
    classDef live fill:#9ccfa0,color:#000,stroke:#3f7d45
    classDef old fill:#f6c177,color:#000,stroke:#b07a1e
    classDef gone fill:#d9d9d9,color:#333,stroke:#888
    class H,W live
    class C,T old
    class F gone
```
- An index is defined by one stanza in `indexes.conf`. **`homePath`, `coldPath`, `thawedPath` are required**: splunkd
  won't start if an index lacks a valid one. Restart after editing `indexes.conf`.
- Defaults from the 10.6.2.5 spec: `frozenTimePeriodInSecs` = 188697600 (**6 years**), `maxTotalDataSizeMB` = 500000
  (**500 GB**), `maxDataSize` = `auto` (750 MB per bucket). Data is frozen when **either** limit is reached.
- **Our disk is 64 GiB, so the 500 GB default means "no limit".** When free space drops below `minFreeSpace` (5000 MB,
  ADR-039), indexing pauses for **every** index. So each of our indexes gets an explicit size cap.
- Index names: lowercase letters, numbers, `_` and `-`; not starting with `_` or `-`; not containing "kvstore".
- The docs example puts the stanza in `etc/system/local`. We put it in our app `lab_indexes/default/` (ADR-047,
  ADR-048): same result in `btool`, and it lives in git.

**Security angle:** an index without a size cap is an easy target. Whoever can flood it with events can fill the disk
and pause indexing for all data, which blinds the SIEM. Caps and disk alerts are the defense.

## Words to know
| Term | Meaning |
|---|---|
| bucket | A folder holding the events of one time range, plus their index files |
| hot / warm / cold | Being written / full, read-only, on fast storage / older, possibly on cheaper storage |
| frozen | Removed from the index: deleted, or archived if you configure that |
| `$SPLUNK_DB` | The folder that holds the indexes: `/opt/splunk/var/lib/splunk` on our server |
| CLI | `/opt/splunk/bin/splunk <command> [<object>] [-<parameter> <value>]...` |

## Plan: what we'll do and how
1. **CLI basics** (about 10 min, `splk-sa-01` as `splunk`): `splunk help`, `splunk status`, `splunk list index`. The
   last one asks for a login, and `btool` doesn't. We'll see why: btool reads files; `list` asks the running splunkd
   over port 8089. Never put the password on the command line (`-auth`): it lands in the shell history.
2. **Read the `main` index:** `btool indexes list main --debug` shows its three paths and where each limit comes from;
   then the real folders in `var/lib/splunk/defaultdb/` and one bucket's name. Small open point from session 15:
   what `index = default` in `inputs.conf` maps to (the spec doesn't say), settled with `btool`.
3. **Build `lab_indexes`** in the repo (`splunk/apps/lab_indexes/default/`): `app.conf` + `indexes.conf` with one
   index and a size cap. Name and cap are decided together in the session. Copy to the host, `btool`, restart.
4. **Send a test event**, search it, and find its hot bucket on disk.
5. **Lookup note** `notes/splunk/indexes.md` (3 review questions).

## Think about before we start
- One index grows with no cap on our 64 GiB disk. What stops first, and does it affect only that index?
- `btool` worked without a password in session 15, and `splunk list index` will ask for one. What's the difference?

## Read first (official docs)
- [Create custom indexes (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/manage-indexes/create-custom-indexes):
  the `indexes.conf` stanza and the naming rules (verified 2026-11-29, 10.6)
- [How the indexer stores indexes (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/manage-index-storage/how-the-indexer-stores-indexes):
  bucket stages and folders (verified 2026-11-29, 10.6)
- [Set a retirement and archiving policy (10.6)](https://help.splunk.com/en/splunk-enterprise/administer/manage-indexers-and-indexer-clusters/10.6/back-up-and-archive-your-indexes/set-a-retirement-and-archiving-policy):
  the two limits that freeze data (verified 2026-11-29, 10.6)
