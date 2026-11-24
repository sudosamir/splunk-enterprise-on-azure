#!/usr/bin/env bash
# check-public-safe.sh: scan files for content that must not be published.
#
# Usage:
#   scripts/check-public-safe.sh            # scan files staged for commit (used by .githooks/pre-commit)
#   scripts/check-public-safe.sh --all      # scan every tracked file
#   scripts/check-public-safe.sh FILE...    # scan specific files (any path, tracked or not)
#
# Exit codes: 0 = clean, 1 = findings, 2 = usage error.
#
# Checks:
#   - GUIDs (Azure subscription/tenant/object IDs, Splunk server GUIDs)
#   - IPv4 addresses that are not private/reserved (RFC1918, CGNAT 100.64/10, loopback,
#     link-local, documentation ranges, Azure platform 168.63.129.16)
#   - secret assignments with a real-looking value (pass4SymmKey, password, token, secret)
#   - private key headers
#   - Tailscale auth/API keys (tskey-)
#   - the phrase "license key"
#   - optional local-only terms, one per line, in .public-safe-terms.local (gitignored),
#     e.g. your employer's name
#   - image files (png, jpg, gif, webp, ...) outside docs/images/: the text checks can't read pixels, so a
#     screenshot showing a subscription ID would pass them. Raw screenshots belong in screenshots/ (gitignored);
#     images in docs/images/ are allowed but listed for a by-eye review (ADR-033). SVG is text: normal checks.
#
# This file contains the patterns themselves, so it is excluded from scanning.
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
self_rel="scripts/check-public-safe.sh"
terms_file="$repo_root/.public-safe-terms.local"

# ---------- collect files ----------
files=()
if [[ $# -eq 0 ]]; then
  while IFS= read -r -d '' f; do files+=("$repo_root/$f"); done \
    < <(git -C "$repo_root" diff --cached --name-only --diff-filter=ACMR -z)
elif [[ "$1" == "--all" ]]; then
  while IFS= read -r -d '' f; do files+=("$repo_root/$f"); done \
    < <(git -C "$repo_root" ls-files -z)
elif [[ "$1" == -* ]]; then
  echo "usage: $0 [--all | FILE...]" >&2; exit 2
else
  files=("$@")
fi

# ---------- patterns ----------
re_guid='[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'
re_ipv4='(^|[^0-9.])([0-9]{1,3}\.){3}[0-9]{1,3}([^0-9.]|$)'
re_privkey='-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'
re_tskey='tskey-[A-Za-z0-9]'
re_licphrase='[Ll]icense [Kk]ey'
# key = value / key: value where value is not an obvious placeholder (<...>, $VAR, ${VAR}, ***, changeme, empty)
re_secret_assign='(pass4SymmKey|password|passwd|secret|token|api[_-]?key)[[:space:]]*[=:][[:space:]]*[^[:space:]<$*{"'"'"'`]'

is_public_ipv4() {
  local ip="$1" a b c d
  IFS=. read -r a b c d <<<"$ip"
  for o in "$a" "$b" "$c" "$d"; do (( o <= 255 )) || return 1; done   # not an IP (e.g. a version string)
  (( a == 10 )) && return 1
  (( a == 172 && b >= 16 && b <= 31 )) && return 1
  (( a == 192 && b == 168 )) && return 1
  (( a == 100 && b >= 64 && b <= 127 )) && return 1                 # CGNAT / Tailscale
  (( a == 127 || a == 0 )) && return 1
  (( a == 169 && b == 254 )) && return 1                            # link-local
  (( a == 168 && b == 63 && c == 129 && d == 16 )) && return 1      # Azure platform DNS/health
  (( a == 192 && b == 0 && c == 2 )) && return 1                    # TEST-NET-1 (docs)
  (( a == 198 && b == 51 && c == 100 )) && return 1                 # TEST-NET-2 (docs)
  (( a == 203 && b == 0 && c == 113 )) && return 1                  # TEST-NET-3 (docs)
  (( a >= 224 )) && return 1                                        # multicast/reserved, broadcast
  return 0
}

findings=0
images_ok=()
report() {   # report FILE LINE MESSAGE (LINE may be empty for whole-file findings)
  if [[ -n "$2" ]]; then echo "  $1:$2: $3"; else echo "  $1: $3"; fi
  findings=$((findings + 1))
}

for f in "${files[@]}"; do
  [[ -f "$f" ]] || continue
  case "$f" in */"$self_rel"|"$self_rel") continue ;; esac
  # images: checked by path, before the binary skip below (ADR-033)
  rel="${f#"$repo_root"/}"
  if [[ "${f,,}" =~ \.(png|jpe?g|gif|webp|bmp|tiff?|heic|avif)$ ]]; then
    if [[ "$rel" == docs/images/* ]]; then
      images_ok+=("$rel")
    else
      report "$rel" "" "image outside docs/images/ (can't be scanned; raw screenshots belong in screenshots/)"
    fi
    continue
  fi
  # skip binary files
  if ! grep -Iq . "$f" 2>/dev/null; then continue; fi

  while IFS=: read -r ln _; do report "$f" "$ln" "GUID"; done \
    < <(grep -nE "$re_guid" "$f" || true)

  while IFS= read -r line; do
    ln="${line%%:*}"; text="${line#*:}"
    while read -r ip; do
      [[ -n "$ip" ]] && is_public_ipv4 "$ip" && report "$f" "$ln" "public IPv4 ($ip)"
    done < <(grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' <<<"$text" || true)
  done < <(grep -nE "$re_ipv4" "$f" || true)

  while IFS=: read -r ln _; do report "$f" "$ln" "private key header"; done \
    < <(grep -nE -- "$re_privkey" "$f" || true)
  while IFS=: read -r ln _; do report "$f" "$ln" "Tailscale key (tskey-)"; done \
    < <(grep -nE "$re_tskey" "$f" || true)
  while IFS=: read -r ln _; do report "$f" "$ln" "phrase 'license key'"; done \
    < <(grep -nE "$re_licphrase" "$f" || true)
  while IFS=: read -r ln _; do report "$f" "$ln" "secret assignment (use a <placeholder>)"; done \
    < <(grep -niE "$re_secret_assign" "$f" | grep -viE '[=:][[:space:]]*(changeme|none|null|false|true|required|optional)\b' || true)

  if [[ -s "$terms_file" ]]; then
    while IFS= read -r term; do
      [[ -z "$term" || "$term" == \#* ]] && continue
      while IFS=: read -r ln _; do report "$f" "$ln" "local-only term"; done \
        < <(grep -niF -- "$term" "$f" || true)
    done < "$terms_file"
  fi
done

if (( ${#images_ok[@]} > 0 )); then
  echo "check-public-safe: ${#images_ok[@]} image(s) in docs/images/ not scanned. Check each by eye (blurred? cropped?):"
  printf '  %s\n' "${images_ok[@]}"
fi

if (( findings > 0 )); then
  echo "check-public-safe: $findings finding(s). Fix or redact before committing." >&2
  exit 1
fi
echo "check-public-safe: clean (${#files[@]} file(s) scanned)"
