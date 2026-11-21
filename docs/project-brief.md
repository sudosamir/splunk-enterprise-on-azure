# Project brief

> Stable document: goals, background, scope and constraints. Changes rarely; current state lives in
> [`status.md`](status.md).

## What this is
A distributed **Splunk Enterprise 10.6** lab on **Microsoft Azure**, built step by step to learn Splunk platform
administration and Azure fundamentals as an engineer, and to pass **SPLK-1003 (Splunk Enterprise Certified Admin)**
along the way. The build, the decisions and the lessons are documented so the repo works as a portfolio piece.

## Author
**Samir Mirzayev**: Cybersecurity Engineer (SOC / blue team, threat detection engineering) and Cybersecurity
Teaching Assistant (teaching SOC analyst students and building Splunk investigation labs for them).

- Background: 1–3 years hands-on; Bachelor's in Computer Science / IT.
- Certifications: SPLK-1002 (Splunk Core Certified Power User), eCTHPv2, RHCSA, SAL1, CompTIA A+.
- Strong: SPL and Splunk Enterprise Security content (correlation searches, detections), Linux administration, automation.
- Closing gaps with this project: **Splunk platform administration** and **Azure**.
- Path: SPLK-1003 → SPLK-2002 (Architect), possibly ES Admin later. Target roles: Splunk Engineer/Admin, Detection Engineer.

## Goals
1. **Really learn Splunk Enterprise administration**: the logic behind each component, how components work together
   in a distributed architecture, and how to operate and improve them.
2. **Pass SPLK-1003** as a side effect of that learning, not as the limiting goal.
3. **Learn Azure fundamentals** by building the infrastructure myself: portal first, then infrastructure as code.
4. Produce a clean **portfolio repo** documenting the build, decisions and lessons.
5. Bring real, best-practice knowledge to Splunk platform work at my job, including a possible best-practice
   redeployment. The lab is **not** designed around any existing environment: it follows official guidance step by step.

## Scope
- **In scope:** core Splunk Enterprise (standalone → distributed → indexer cluster → search head cluster →
  hardening/operations), forwarders, Azure networking/compute basics, Tailscale connectivity, Terraform rebuild.
- **Out of scope (for now):** Enterprise Security, SOAR, UBA, ITSI ([ADR-008](decisions.md#adr-008-scope-core-splunk-enterprise-only)).

## Learning approach
- **Docs first, briefly, then practice.** Each topic starts from the official doc page, a few key bullets, then hands-on.
- **Understand the why**: components, ports, config files, what breaks if done differently.
- **Best practice without overengineering**: Splunk Validated Architectures and official guidance, sized for a lab.
- **Never assume**: version-specific behavior (10.6 vs 9.x courses), Azure policy/quota behavior and tooling flags get verified.
- **Lookup notes, not memorization**: concise cards in [`notes/`](../notes/README.md).
- **Phases and milestones, no calendar**: depth over speed, balanced coverage beyond the exam ([roadmap](roadmap.md)).

## Environment and constraints (summary)
- Azure subscription provided by the academy (Owner role; usage for this lab approved by the subscription
  administrator). Policies cap VM sizes at 2 vCPU / 8 GB, allow Standard SSD only, and deny VPN Gateway.
  Details: [`azure-environment.md`](azure-environment.md).
- Region **Germany West Central**; regional quota 33 vCPUs, VM-family quotas 10 each.
- **Splunk Developer license** (installed on the License Manager only, never committed).
- Workstation: Windows 11 + WSL Ubuntu (all CLI work), VS Code, Claude Code, az CLI, git, gh, jq.
- Remote log sources: a local VMware Workstation lab (GOAD-Light AD: DC01, DC02, SRV02) and a VPS, connected over Tailscale.
- Lab VMs run only while working and are deallocated otherwise (cost).

## Learning resources
- **Official docs (primary):** [help.splunk.com](https://help.splunk.com) (Splunk Enterprise 10.x docs live only there;
  docs.splunk.com covers ≤ 9.4.x). Key manuals:
  - Splunk Validated Architectures, Admin Manual, Distributed Deployment Manual
  - Distributed Search, Managing Indexers and Clusters, Forwarding Data, Getting Data In
  - Capacity Planning (reference hardware), Monitoring Splunk Enterprise, Troubleshooting Manual, `.conf` spec files
- **Microsoft Learn** for Azure.
- **SPLK-1003 blueprint:** see [`exam/splk-1003-blueprint-map.md`](exam/splk-1003-blueprint-map.md).
- **Course:** *Complete Splunk Enterprise Certified Admin Course (NEW)*, Saif Al-Shoker (Udemy). It covers 9.x, so the UI may differ from 10.6.
