#!/usr/bin/env bash
# List the user's own Codex sessions (app, IDE, terminal) active since a date.
# Usage: sessions.sh [YYYY-MM-DD]   (default: today, local time)
# Prints: name | source | project directory | session id
#
# Codex has no non-interactive command for this, so the script reads Codex's
# internal files: the first line (session_meta) of each rollout under
# ~/.codex/sessions, and ~/.codex/session_index.jsonl for names. Sessions
# started by `codex exec`, including forks made by run.sh, are skipped.
set -euo pipefail

since=${1:-$(date +%F)}
codex_home=${CODEX_HOME:-$HOME/.codex}
index="$codex_home/session_index.jsonl"

find "$codex_home/sessions" -name '*.jsonl' -newermt "$since 00:00" -print0 |
  xargs -0 ls -t |
  while IFS= read -r file; do
    head -n 1 "$file" |
      jq -r '.payload | select((.source | type) == "string" and .source != "exec") | [.id, .source, .cwd] | @tsv'
  done |
  while IFS=$'\t' read -r id source cwd; do
    name=$(grep -F "\"$id\"" "$index" 2> /dev/null | tail -n 1 | jq -r '.thread_name // empty')
    printf '%s | %s | %s | %s\n' "${name:-(unnamed)}" "$source" "$cwd" "$id"
  done
