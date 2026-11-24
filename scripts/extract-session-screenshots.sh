#!/usr/bin/env bash
# extract-session-screenshots.sh: save the images pasted into a Claude Code session, unchanged (ADR-033).
#
# Claude Code keeps every pasted image (base64) in the session transcript:
# ~/.claude/projects/<project>/<session-id>.jsonl. This saves the ones pasted since the last commit
# (= since the previous /session-end) into DEST_DIR as pasted-YYYYMMDD-HHMMSS-N.<ext>. Claude renames them.
#
# Usage: scripts/extract-session-screenshots.sh DEST_DIR TRANSCRIPT.jsonl...
#        SINCE=<time> overrides the start time (anything `date -d` accepts).
#
# Only images the user pasted (not images returned by tools). Never overwrites. Verified 2026-11-24: the saved
# files are byte-identical to the Windows originals (up to 1920 px wide; wider is untested).
set -euo pipefail

[[ $# -ge 2 ]] || { echo "usage: $0 DEST_DIR TRANSCRIPT.jsonl..." >&2; exit 2; }
dest="$1"; shift
since="${SINCE:-$(git log -1 --format=%cI)}"
mkdir -p "$dest"

n=0
while IFS=$'\t' read -r ts idx media data; do
  name="$dest/pasted-$(date -d "$ts" +%Y%m%d-%H%M%S)-$idx.${media#image/}"
  [[ -e "$name" ]] && continue
  printf '%s' "$data" | base64 -d > "$name"
  echo "  saved: $name"; n=$((n + 1))
done < <(jq -r --argjson since "$(date -d "$since" +%s)" '
    select(.type == "user") | .timestamp as $ts
    | select(($ts | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601) >= $since)
    | [.message.content? | arrays | .[] | select(.type == "image" and .source.type == "base64")]
    | to_entries[] | [$ts, (.key + 1 | tostring), .value.source.media_type, .value.source.data] | @tsv' "$@")

echo "extract-session-screenshots: $n image(s) pasted since $since saved to $dest"
