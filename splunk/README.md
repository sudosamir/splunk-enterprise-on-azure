# Splunk configuration as code

All Splunk configuration we write lives here as **apps**, in directories that mirror where each app is deployed from.
Conventions: [`.claude/rules/splunk-config.md`](../.claude/rules/splunk-config.md).

| Repo directory | Deployed by | Server path | Targets | Phase |
|---|---|---|---|---|
| [`deployment-apps/`](deployment-apps/) | Deployment Server (10.x: *agent management*) on `splk-mgmt-02` | `$SPLUNK_HOME/etc/deployment-apps/` | Universal Forwarders and the HF **only** | 3 |
| [`manager-apps/`](manager-apps/) | Cluster Manager on `splk-mgmt-01` | `$SPLUNK_HOME/etc/manager-apps/` | Indexer cluster peers | 4 |
| [`shcluster-apps/`](shcluster-apps/) | SHC Deployer on `splk-mgmt-01` | `$SPLUNK_HOME/etc/shcluster/apps/` | SHC members | 5 |
| [`apps/`](apps/) | **nothing**: copied by hand / script (ADR-047) | `$SPLUNK_HOME/etc/apps/` | The standalone `splk-sa-01`; from Phase 3 the management nodes' own config (DS, CM, Deployer, LM, MC) | 2 |
| [`install/`](install/) | by hand / scripts | n/a | Install and bootstrap notes/scripts (no secrets; `user-seed.conf` never committed) | 2 |

**Never** use the deployment server to push to indexer peers or SHC members (Splunk 10.6:
[plan an agent management deployment](https://help.splunk.com/en/splunk-enterprise/administer/update-your-deployment/10.6/configure-the-agent-management-system/plan-a-deployment)).

## App naming
Prefix `lab_` (mirrors Splunk's `org_` base-config convention), scoped by target:
| Example | Purpose |
|---|---|
| `lab_all_deploymentclient` | Points UFs/HF at the deployment server |
| `lab_all_forwarder_outputs` | `outputs.conf`: where forwarders send data |
| `lab_all_indexes` | Index definitions |
| `lab_cluster_indexer_base` | Indexer cluster peer base config |
| `lab_<source>_inputs` | Inputs for a data source (e.g. `lab_linux_inputs`, `lab_windows_inputs`) |
| `lab_web_ssl` | `web.conf`: HTTPS for Splunk Web on every full instance that runs it (ADR-046, ADR-047) |
| `lab_alert_email` | `alert_actions.conf`: `allowedDomainList = deny_all` (no email of search results from the lab) |

## App layout
`lab_` apps ship every setting in `default/`; `local/` never goes into the repo (ADR-048). On a host, a `local/` in a
`lab_` app means a runtime UI/CLI change: fold it back into `default/` here. Changes to a third-party add-on go in that
add-on's own `local/`, decided per case.

## Secrets
Real `pass4SymmKey`, passwords and HEC tokens never go in these apps. Use `<placeholder>` values in the repo and set
real values on the servers (from `secrets/`).
