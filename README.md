# Splunk Enterprise on Azure: a distributed admin lab

A hands-on build of a distributed **Splunk Enterprise 10.6** deployment on **Microsoft Azure**. It goes from a single
instance to an indexer cluster and a search head cluster, then hardening and a Terraform rebuild. Every decision,
problem and lesson is documented along the way.

The goal is to learn Splunk platform administration properly (and pass SPLK-1003 as a side effect), following
[Splunk Validated Architectures](https://help.splunk.com/en/data-management/splunk-validated-architectures) and
official documentation, sized for a lab.

> Status: Phases 0 and 1 are done; **Phase 2 (standalone Splunk) is in progress**: Splunk is installed on `splk-sa-01`,
> with HTTPS, the first lab apps and config precedence done. See [`docs/status.md`](docs/status.md).

## Architecture (target)
| Tier | Nodes | Role | Size |
|---|---|---|---|
| Access | `gw-01` | Tailscale subnet router (no public IPs on Splunk nodes) | D2s_v6 |
| Management | `splk-mgmt-01` | Cluster Manager + SHC Deployer | D2s_v6 / D2s_v7 |
| | `splk-mgmt-02` | Deployment Server (agent management) + Monitoring Console + License Manager | D2s_v6 / D2s_v7 |
| Indexing | `splk-idx-01..03` | Indexer cluster peers | D2s_v6 |
| Search | `splk-sh-01..03` | Search head cluster members | D2s_v7 |
| Ingest | `splk-hf-01` | Heavy forwarder (syslog, APIs, HEC) | D2s_v6 / D2s_v7 |
| Sources | GOAD AD lab, Linux/Windows VMs, VPS | Universal Forwarders / syslog over Tailscale | local |

- **Platform:** Rocky Linux 9 in a single VNet (`10.10.0.0/16`, Germany West Central), one subnet and one NSG per tier.
- **Licensing:** Splunk Developer license on the License Manager.
- **Details:**
  - [topology & diagram](docs/architecture/topology.md)
  - [network](docs/architecture/network.md)
  - [sizing](docs/architecture/sizing.md)
- **Why it looks like this:** [decision log](docs/decisions.md).

## Phases
| # | Phase | Status |
|---|---|---|
| 0 | Repo & documentation system | Done |
| 1 | Azure foundations (network, NSGs, Tailscale gateway, cost controls) | Done |
| 2 | Standalone Splunk (install, config layering, indexes, licensing, users, inputs, parsing) | In progress |
| 3 | Distributed, non-clustered (distributed search, LM, MC, deployment server, heavy forwarder) | Not started |
| 4 | Indexer cluster | Not started |
| 5 | Search head cluster | Not started |
| 6 | Hardening, operations, Terraform rebuild | Not started |

Full checklists: [`docs/roadmap.md`](docs/roadmap.md). Exam mapping: [`docs/exam/splk-1003-blueprint-map.md`](docs/exam/splk-1003-blueprint-map.md).

## How this repo is organized
| Path | Contents |
|---|---|
| [`docs/`](docs/) | Status, roadmap, decisions (ADRs), issues, session journal, Azure environment, architecture, templates |
| [`notes/`](notes/README.md) | Concise lookup notes (Splunk, Azure, Linux) |
| [`infra/`](infra/) | Azure portal build log, az CLI snippets, Terraform (later) |
| [`splunk/`](splunk/README.md) | Splunk configuration as code: deployment apps, cluster manager apps, SHC deployer apps |
| [`scripts/`](scripts/README.md) | Lab operations and a pre-commit check that keeps the repo free of secrets |
| `.claude/` | Claude Code project configuration (rules, skills, a docs-verification agent, permissions) used as a learning mentor |

## About
Built by **Samir Mirzayev**, Cybersecurity Engineer (SOC / detection engineering) and Cybersecurity Teaching
Assistant. Background: [`docs/project-brief.md`](docs/project-brief.md).

No secrets, subscription identifiers or public IP addresses are stored in this repository.
