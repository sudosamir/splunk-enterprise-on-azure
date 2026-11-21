# secrets/

Local-only folder for lab secrets. **Everything in this folder except this README is gitignored**
(see `.gitignore`: `secrets/*` + `!secrets/README.md`). Claude Code is also denied Read/Edit access to
`secrets/**` in `.claude/settings.json`, so it never loads these files into a session transcript.

## What goes here
| File (suggested name) | Content |
|---|---|
| `splunk-developer.lic` | Splunk Developer license (installed only on the License Manager) |
| `splunk-admin.txt` | Splunk `admin` password(s) per instance |
| `pass4SymmKey.txt` | `pass4SymmKey` values (license manager, indexer cluster, SHC) |
| `tailscale-authkey.txt` | Tailscale auth keys (short-lived, single-use preferred) |
| `hec-tokens.txt` | HTTP Event Collector tokens |

## Rules
- Never `git add -f` anything in this folder.
- Never paste these values into docs, notes, journal entries, issues, or chat with Claude. Use placeholders such as
  `<pass4SymmKey>` or `$SPLUNK_ADMIN_PW` in tracked files.
- `scripts/check-public-safe.sh` (run by the pre-commit hook) is the last line of defense, not the first.
- Rotate anything that ever lands in git history. Rewriting history is not enough once it has been pushed.

> Claude cannot edit this README (deny rule). Edit it by hand if needed.
