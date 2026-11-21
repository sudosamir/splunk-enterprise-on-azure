---
paths:
  - "splunk/**"
---

# Splunk configuration conventions

## Config as code, in apps
- All Splunk config lives in **apps**. Avoid `$SPLUNK_HOME/etc/system/local/` except where unavoidable (e.g. a
  bootstrap `server.conf`/`user-seed.conf` at install). Say why whenever it is unavoidable.
- App names use the `lab_` prefix (mirrors Splunk's `org_` base-config convention), e.g.
  `lab_all_forwarder_outputs`, `lab_all_deploymentclient`, `lab_cluster_indexer_base`, `lab_all_indexes`.
- `default/` vs `local/` inside our own apps: **decide when we build the first app** (Phase 2/3) and record an ADR.
  It interacts with each deployment mechanism: e.g. the SHC deployer handles an app's `local/` specially on push,
  and Splunk's own base-config apps ship settings in `local/`. Verify against 10.x docs before choosing.
- Changes made on a server via UI/CLI land in `local/`. Fold them back into the repo, or the next push may overwrite them.

## Which repo directory deploys from where
| Repo path | Deployed by | Server path | Targets |
|---|---|---|---|
| `splunk/deployment-apps/` | Deployment Server | `$SPLUNK_HOME/etc/deployment-apps/` | UFs and the HF **only** |
| `splunk/manager-apps/` | Cluster Manager | `$SPLUNK_HOME/etc/manager-apps/` | Indexer cluster peers |
| `splunk/shcluster-apps/` | SHC Deployer | `$SPLUNK_HOME/etc/shcluster/apps/` | SHC members |
| `splunk/install/` | by hand / scripts | n/a | Install & bootstrap notes/scripts |

**Never** use the DS to push to indexer peers (CM's job) or SHC members (Deployer's job).

## Every config change
1. State which instance(s), file and stanza, and why.
2. After applying: `splunk btool <conf> list --debug [stanza]` to confirm the effective value and which file won.
3. Restart or reload only what is needed, and say which one applies (some settings need a restart, others reload via REST or a CLI `reload`).
4. Check `splunkd.log` / `index=_internal` for errors.

## Version care
- Target **Splunk Enterprise 10.6**. Course material is 9.x. **Verify** settings, defaults, ports and UI paths
  against 10.x docs (help.splunk.com) or the `.conf.spec` files on the server (`$SPLUNK_HOME/etc/system/README/`).
- Known areas to double-check in 10.6:
  - the KV store backend (PostgreSQL) and its port
  - the version string format
  - deprecated settings (`master_uri` → `manager_uri`, etc.)

## Never commit
`user-seed.conf`, `splunk.secret`, `passwd`, license files, real `pass4SymmKey` / HEC tokens / passwords.
Use placeholders like `<pass4SymmKey>`. See `.claude/rules/security-and-secrets.md`.
