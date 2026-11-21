# Security & public-safe rules

This repo is private now and **will be made public**. Anything tracked must be safe to publish.

## Never write into tracked files
- Secrets of any kind:
  - passwords
  - `pass4SymmKey` values
  - HEC tokens
  - Tailscale auth keys
  - private keys
  - `splunk.secret`
  - the license file or its contents
- Azure subscription IDs, tenant IDs, tenant domain names, object IDs: **any GUID from Azure output**.
- Public IP addresses (Azure, VPS, home). Private RFC1918 lab IPs (10.10.x.x) are fine.
  Avoid tailnet 100.x addresses; use MagicDNS names.
- The name of Samir's employer: refer to it only as **"work"**. No internal details about work systems.
- Personal data beyond the professional summary in `docs/project-brief.md`.

When pasting command output into docs, **redact first** (`<subscription-id>`, `<public-ip>`, `<redacted>`).
In config examples use placeholders: `pass4SymmKey = <pass4SymmKey>`, `$SPLUNK_ADMIN_PW`.

## Where secrets live
- `secrets/` (gitignored except its README). Claude has **no Read/Edit access** to it.
- `CLAUDE.local.md` is gitignored but loaded into every session, so it is **not** a place for secrets either.

## Leak check
- `scripts/check-public-safe.sh` runs via `.githooks/pre-commit`. `/session-end` also runs it before proposing a commit.
- Its patterns cover:
  - GUIDs
  - non-private IPv4 addresses
  - secret assignments
  - private-key headers
  - Tailscale keys
  - local-only terms in `.public-safe-terms.local`
- A hit blocks the commit. Fix the content; don't bypass it with `--no-verify` without Samir's explicit OK.

## Claude Code permissions model (`.claude/settings.json`)
- Order is **deny → ask → allow**, and the first match wins: a matching ask rule beats any allow rule.
- **allow: narrow and exact** (ISS-008, ISS-009).
  - Fixed git forms only, e.g. `git status`, `git diff --stat`, `git log --oneline -10` (plus `git ls-files`/`check-ignore`).
  - Read-only `az … list/show`, `gh auth status` (no flags), `gh repo view`, `ls`, `wc`, the leak check.
  - **Everything else prompts: your prompt is the real control.**
  - File reading/searching goes through Claude's Read/Glob/Grep tools, which honor the deny rules. Bash `cat/head/tail/grep/jq` prompt.
- **ask:** anything that creates cost, changes state, deletes, commits, pushes, connects to hosts or installs packages.
  The ask list stays in force even if a broader allow rule is added to `settings.local.json` later.
- **deny** (best effort; string matching can never be complete):
  - `Read()`/`Edit()` of:
    - `secrets/**`, license files, `user-seed.conf`, `splunk.secret`, keys, `.env*`, Terraform state
    - `~/.ssh/`, `~/.azure/`, `~/.config/gh/`, `~/.git-credentials`, `~/.claude/.credentials.json`
  - a Bash twin for each of those paths (any command mentioning them)
  - token printers: `gh auth token`, `gh auth status -…`, `az account get-access-token`, `az … --debug`
  - git `--out…`, `--no-i…`, `--ext…` (many git commands accept abbreviated long options)
  - `rm -rf`, force-push, `gh repo delete`
- Consequence: Claude can't run `ssh -i ~/.ssh/...`. Use `~/.ssh/config` `Host` entries with `IdentityFile` so the
  command is just `ssh <host>`.
- **Never "always allow" a broad pattern** (e.g. `Bash(git diff *)`, `Bash(cat *)`) from a prompt: that would reopen these gaps.
- Permission patterns are **guardrails, not a security boundary**. Options, variables and scripts can get around them (per
  Claude Code docs). The real protection is the combination of gitignore, deny rules, the pre-commit check and review.
- Docs: <https://code.claude.com/docs/en/permissions>
