# Scripts

| Script | Purpose | Mutating? | Status |
|---|---|---|---|
| [`check-public-safe.sh`](check-public-safe.sh) | Leak check: GUIDs, public IPv4, secret assignments, private keys, Tailscale keys, local-only terms. Run by `.githooks/pre-commit` and `/session-end` | No | Done |
| `lab-status.sh` | List lab VMs (by tag `project=splunk-lab`) with power state; quota usage | No | TODO (phase 1) |
| `lab-start.sh` | Start lab VMs by tag (optionally by `role`) | **Yes**: costs money | TODO (phase 1) |
| `lab-stop.sh` | **Deallocate** lab VMs by tag; verify nothing is left running | **Yes** | TODO (phase 1) |

## Conventions
- Bash, `set -euo pipefail`, always `--subscription "Samir"`, select by tag, print the plan before acting.
- Never hard-code IDs or public IPs.
- Mutating scripts need an explicit OK each time when run through Claude.

## check-public-safe.sh
```bash
scripts/check-public-safe.sh            # staged files (what the pre-commit hook runs)
scripts/check-public-safe.sh --all      # every tracked file
scripts/check-public-safe.sh FILE...    # specific files
```
- Enable the hook once per clone: `git config core.hooksPath .githooks`.
- Put private terms (e.g. your employer's name), one per line, in `.public-safe-terms.local` (gitignored).
- False positive? Fix the content (use a placeholder or a documentation IP like 192.0.2.10) rather than weakening the script.
