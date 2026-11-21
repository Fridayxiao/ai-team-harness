#!/usr/bin/env bash
# groupchat.sh - append-only shared chat board for concurrently running coding agents.
#
# Messages are the source of truth. Claims are advisory coordination records,
# not filesystem locks. Generated views are optional snapshots.

set -euo pipefail

VERSION="2.0.0"
DIRNAME=".groupchat"

# ---------------------------------------------------------------- utilities

die() { printf 'groupchat: %s\n' "$*" >&2; exit 1; }

validate_agent() {
  case "$1" in
    ''|*[!A-Za-z0-9_-]*|*--*) die "agent name must be [A-Za-z0-9_-] with no '--' (got '$1')" ;;
  esac
}

now_iso()   { date -u +%Y-%m-%dT%H:%M:%SZ; }
now_stamp() { date -u +%Y%m%dT%H%M%SZ; }

# Walk up from $PWD looking for .groupchat. GROUPCHAT_DIR overrides the search.
find_root() {
  if [ -n "${GROUPCHAT_DIR:-}" ]; then printf '%s\n' "$GROUPCHAT_DIR"; return 0; fi
  local d; d=$(pwd -P)
  while [ "$d" != "/" ]; do
    [ -d "$d/$DIRNAME" ] && { printf '%s\n' "$d/$DIRNAME"; return 0; }
    d=$(dirname "$d")
  done
  [ -d "/$DIRNAME" ] && { printf '%s\n' "/$DIRNAME"; return 0; }
  return 1
}

require_root() {
  ROOT=$(find_root) || die "no $DIRNAME here or in any parent. Run: groupchat.sh init"
  MSGDIR="$ROOT/messages"
}


# Read one frontmatter field from a message file.
field() { sed -n "s/^$2: //p" "$1" | head -1; }

# Print the message body: everything after the closing --- of the frontmatter,
# with the separator blank line trimmed.
# Only the first two --- lines are delimiters; a horizontal rule in the body survives.
body_of() { awk 'BEGIN{n=0;started=0} n<2 && /^---$/{n++; next} n>=2{if(!started && $0==""){next} started=1; print}' "$1"; }

esc_html() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

# Message order is chronological across seconds, arbitrary within a second.
all_msgs() { find "$MSGDIR" -maxdepth 1 -name '*.md' 2>/dev/null | sort; }

msg_id() { basename "$1" .md; }

# --------------------------------------------------------------------- init

cmd_init() {
  local topic="" dir="" charter
  while [ $# -gt 0 ]; do
    case "$1" in
      --topic) topic="${2:-}"; shift 2 ;;
      --dir)   dir="${2:-}"; shift 2 ;;
      *) die "init: unknown argument '$1'" ;;
    esac
  done
  local root="${dir:-$(pwd -P)/$DIRNAME}"
  mkdir -p "$root/messages"
  charter="$root/CHARTER.md"
  if [ ! -f "$charter" ]; then
    cat >"$charter" <<EOF
# Charter

Created: $(now_iso)

## Goal

${topic:-<state the shared goal here - what does done look like?>}

## Roster

| Agent | Owns | Notes |
|---|---|---|
| lead | coordination, conflict calls, final synthesis | |

## Ground rules

- Everyone works in the same working tree. Claim before you touch a file:
  \`post --type claim --files "path/a,path/b"\`. Run \`board\` first; if a file
  is already claimed, negotiate in chat instead of editing it.
- Post a short status before long work and immediately after finishing (\`--type done\`).
- Never edit another agent's message. Never hand-edit CHAT.md or chat.html.
- Blocked or disagreeing? Post \`--type blocker\` and switch to unblocked work.
EOF
  fi
  [ -f "$root/.gitignore" ] || cat >"$root/.gitignore" <<'EOF'
CHAT.md
chat.html
*.tmp
.post.*
EOF
  printf 'Initialized %s\n' "$root"
  printf 'Next: edit %s, then per agent terminal: groupchat.sh join --as <name> --role "<role>"\n' "$charter"
}

# --------------------------------------------------------------------- post

cmd_post() {
  local from="" to="all" type="msg" re="" task="" files="" body=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --as|--from) from="${2:-}"; shift 2 ;;
      --to)        to="${2:-}"; shift 2 ;;
      --type)      type="${2:-}"; shift 2 ;;
      --re)        re="${2:-}"; shift 2 ;;
      --task)      task="${2:-}"; shift 2 ;;
      --files)     files="${2:-}"; shift 2 ;;
      --)          shift; body="$*"; break ;;
      -)           body="-"; break ;;
      -*)          die "post: unknown flag '$1'" ;;
      *)           body="$*"; break ;;
    esac
  done
  [ -n "$from" ] || die "post: --as <agent> is required"
  # The agent name goes into the filename, which is also the message id.
  validate_agent "$from"
  case "$type" in
    msg|question|answer|status|claim|done|decision|blocker|review|handoff|system) ;;
    *) die "post: unknown --type '$type' (msg question answer status claim done decision blocker review handoff system)" ;;
  esac
  if [ -z "$body" ] || [ "$body" = "-" ]; then body=$(cat); fi
  [ -n "$body" ] || die "post: empty body"
  [ "$type" = "claim" ] && [ -z "$files" ] && \
    printf 'groupchat: warning - claim without --files cannot be collision-checked\n' >&2

  require_root
  if [ "$type" = "done" ]; then
    case "$re" in
      ''|*[!A-Za-z0-9_-]*) die "done: --re <full-claim-message-id> is required" ;;
    esac
    local claim="$MSGDIR/$re.md"
    [ -f "$claim" ] && [ "$(field "$claim" type)" = "claim" ] \
      || die "done: --re must identify a claim"
    [ "$(field "$claim" from)" = "$from" ] || die "done: only the claim owner may close it"
    if [ -n "$task" ] && [ "$task" != "$(field "$claim" task)" ]; then
      die "done: --task does not match the referenced claim"
    fi
  fi
  local id file stamp temp
  stamp=$(now_stamp)
  temp=$(mktemp "$MSGDIR/.post.XXXXXXXX")
  id="${stamp}--${from}--${temp##*.}"
  file="$MSGDIR/$id.md"
  {
    printf -- '---\n'
    printf 'id: %s\n' "$id"
    printf 'from: %s\n' "$from"
    printf 'to: %s\n' "$to"
    printf 'type: %s\n' "$type"
    printf 'ts: %s\n' "$(now_iso)"
    [ -n "$re" ]    && printf 're: %s\n' "$re"
    [ -n "$task" ]  && printf 'task: %s\n' "$task"
    [ -n "$files" ] && printf 'files: %s\n' "$files"
    printf -- '---\n\n'
    printf '%s\n' "$body"
  } > "$temp"
  # Publish a complete message without overwriting an existing message.
  ln "$temp" "$file"
  rm "$temp"
  printf '%s\n' "$id"

  # A claim that collides with someone else's open claim is worth shouting about.
  if [ "$type" = "claim" ] && [ -n "$files" ]; then
    local clash; clash=$(collisions_for "$from" "$files" || true)
    [ -n "$clash" ] && printf 'groupchat: WARNING - file already claimed:\n%s\n' "$clash" >&2
  fi
  return 0
}

# --------------------------------------------------------------------- join

cmd_join() {
  local as="" role=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --as)   as="${2:-}"; shift 2 ;;
      --role) role="${2:-}"; shift 2 ;;
      *) die "join: unknown argument '$1'" ;;
    esac
  done
  [ -n "$as" ] || die "join: --as <agent> is required"
  validate_agent "$as"
  require_root
  cmd_post --as "$as" --type system "joined as **$as**${role:+ - $role}" >/dev/null
  printf '%s joined. Charter:\n\n' "$as"
  cat "$ROOT/CHARTER.md"
  printf '\n'
  cmd_board
}

# --------------------------------------------------------------------- read

cmd_read() {
  local all=0 f
  case "${1:-}" in
    --all) all=1; shift ;;
  esac
  [ "$#" -eq 0 ] || die "usage: read [--all]"
  require_root
  local messages; messages=$(all_msgs)
  [ "$all" -eq 1 ] || messages=$(printf '%s\n' "$messages" | tail -20)
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    printf '### [%s] %s -> %s (%s)\nid: %s\n' \
      "$(field "$f" type)" "$(field "$f" from)" "$(field "$f" to)" "$(field "$f" ts)" "$(msg_id "$f")"
    local k value
    for k in re task files; do
      value=$(field "$f" "$k"); [ -z "$value" ] || printf '%s: %s\n' "$k" "$value"
    done
    printf '\n'; body_of "$f"; printf '\n'
  done <<< "$messages"
}

# ------------------------------------------------------- claims and the board

# Emit "task|owner|ts|files|id|headline" for every open claim.
open_claims() {
  local f type task dones=() line d owner closed re id
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    [ "$(field "$f" type)" = "done" ] || continue
    dones+=("$f")
  done <<< "$(all_msgs)"

  while IFS= read -r f; do
    [ -n "$f" ] || continue
    type=$(field "$f" type); [ "$type" = "claim" ] || continue
    id=$(msg_id "$f"); owner=$(field "$f" from)
    task=$(field "$f" task)
    closed=0
    if [ "${#dones[@]}" -gt 0 ]; then
      for d in "${dones[@]}"; do
        [ "$(field "$d" from)" = "$owner" ] || continue
        re=$(field "$d" re)
        if [ "$re" = "$id" ]; then
          closed=1; break
        fi
        # Preserve historical task-only completions, scoped to the owner and
        # earlier claims. New completions require an exact claim reference.
        if [ -z "$re" ] && [ -n "$task" ] && [ "$d" \> "$f" ] \
          && [ "$(field "$d" task)" = "$task" ]; then
          closed=1; break
        fi
      done
    fi
    [ "$closed" -eq 1 ] && continue
    [ -n "$task" ] || task="$id"
    line="$task|$(field "$f" from)|$(field "$f" ts)|$(field "$f" files)|$id|$(body_of "$f" | head -1)"
    printf '%s\n' "$line"
  done <<< "$(all_msgs)"
}

# Files in $2 (comma-separated) already held by an open claim from someone else.
collisions_for() {
  local me="$1" want="$2" c owner cfiles p q
  # Note the trailing newlines: `read` returns false on an unterminated final
  # line, which would silently skip the last (or only) path.
  printf '%s\n' "$want" | tr ',' '\n' | while IFS= read -r p; do
    p=$(printf '%s' "$p" | sed -e 's/^ *//' -e 's/ *$//'); [ -n "$p" ] || continue
    while IFS= read -r c; do
      [ -n "$c" ] || continue
      owner=$(printf '%s' "$c" | cut -d'|' -f2); [ "$owner" = "$me" ] && continue
      cfiles=$(printf '%s' "$c" | cut -d'|' -f4)
      printf '%s\n' "$cfiles" | tr ',' '\n' | while IFS= read -r q; do
        q=$(printf '%s' "$q" | sed -e 's/^ *//' -e 's/ *$//'); [ -n "$q" ] || continue
        [ "$p" = "$q" ] && printf -- '  %s <- claimed by %s (%s)\n' "$p" "$owner" "$(printf '%s' "$c" | cut -d'|' -f1)"
      done
    done <<< "$(open_claims)"
  done
}

cmd_board() {
  require_root
  local claims; claims=$(open_claims)
  printf '## Open claims\n\n'
  if [ -z "$claims" ]; then
    printf -- '- (none)\n'
  else
    local c
    while IFS= read -r c; do
      [ -n "$c" ] || continue
      printf -- '- %-28s %-12s %s\n' \
        "$(printf '%s' "$c" | cut -d'|' -f1)" \
        "$(printf '%s' "$c" | cut -d'|' -f2)" \
        "$(printf '%s' "$c" | cut -d'|' -f6-)"
      printf '    claim: %s\n' "$(printf '%s' "$c" | cut -d'|' -f5)"
      local ff; ff=$(printf '%s' "$c" | cut -d'|' -f4)
      [ -n "$ff" ] && printf '    files: %s\n' "$ff"
    done <<< "$claims"
  fi

  # Two open claims naming the same file is the collision this board exists to catch.
  printf '\n## Collisions\n\n'
  local seen="" dup="" c owner ff p
  while IFS= read -r c; do
    [ -n "$c" ] || continue
    owner=$(printf '%s' "$c" | cut -d'|' -f2)
    ff=$(printf '%s' "$c" | cut -d'|' -f4)
    while IFS= read -r p; do
      p=$(printf '%s' "$p" | sed -e 's/^ *//' -e 's/ *$//'); [ -n "$p" ] || continue
      if printf '%s' "$seen" | grep -qxF "$p"; then dup="$dup$p"$'\n'; fi
      seen="$seen$p"$'\n'
    done <<< "$(printf '%s' "$ff" | tr ',' '\n')"
  done <<< "$claims"
  dup=$(printf '%s' "$dup" | sort -u | sed '/^$/d')
  if [ -z "$dup" ]; then printf -- '- (none)\n'; else
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      # Match complete comma-separated paths, not substrings or regexes.
      printf -- '- %s claimed by: %s\n' "$p" \
        "$(printf '%s\n' "$claims" | awk -F'|' -v p="$p" '{n=split($4, paths, ","); for(i=1;i<=n;i++) {gsub(/^ +| +$/, "", paths[i]); if(paths[i]==p) {printf "%s ", $2; break}}}')"
    done <<< "$dup"
  fi

  printf '\n## Recently done\n\n'
  local f n=0
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    [ "$(field "$f" type)" = "done" ] || continue
    n=$((n+1))
    printf -- '- %s  %s  %s\n' "$(field "$f" ts)" "$(field "$f" from)" "$(body_of "$f" | head -1)"
  done <<< "$(all_msgs | tail -40)"
  [ "$n" -eq 0 ] && printf -- '- (none)\n'
  return 0
}

# ----------------------------------------------------------- optional views

cmd_render() {
  require_root
  render_now
  printf '%s\n%s\n' "$ROOT/CHAT.md" "$ROOT/chat.html"
}

render_now() {
  local md="$ROOT/CHAT.md" html="$ROOT/chat.html" f meta
  local mdt="$md.$$.tmp" htmlt="$html.$$.tmp"

  {
    printf '<!-- GENERATED by groupchat.sh. Do not edit; post a message instead. -->\n\n'
    [ -f "$ROOT/CHARTER.md" ] && { cat "$ROOT/CHARTER.md"; printf '\n---\n\n'; }
    printf '# Transcript\n\n'
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      printf '### %s - **%s** -> %s - `%s`\n\n' \
        "$(field "$f" type)" "$(field "$f" from)" "$(field "$f" to)" "$(field "$f" ts)"
      body_of "$f"
      printf '\n\n'
    done <<< "$(all_msgs)"
  } > "$mdt"
  mv "$mdt" "$md"

  {
    cat <<'HEAD'
<!doctype html>
<meta charset="utf-8">
<title>Agent group chat</title>
<style>
:root{color-scheme:dark}
body{margin:0;font:14px/1.55 ui-sans-serif,-apple-system,Segoe UI,sans-serif;background:#0f1115;color:#e6e6e6}
header{position:sticky;top:0;background:#171a21;padding:12px 20px;border-bottom:1px solid #262b36}
header h1{margin:0;font-size:15px;font-weight:600}
header span{color:#8b93a3;font-size:12px}
main{max-width:900px;margin:0 auto;padding:20px}
.m{border:1px solid #262b36;border-radius:8px;margin:0 0 12px;background:#151821;overflow:hidden}
.h{display:flex;gap:8px;align-items:baseline;padding:8px 12px;background:#1b1f29;font-size:12px}
.h .who{font-weight:700;color:#7fb2ff}
.h .to{color:#8b93a3}
.h .ts{margin-left:auto;color:#6b7280;font-variant-numeric:tabular-nums}
.t{font-size:10px;letter-spacing:.06em;text-transform:uppercase;padding:1px 6px;border-radius:4px;background:#2a3140;color:#9fb0c9}
.t.claim{background:#3a2f12;color:#f0c674}.t.done{background:#14351f;color:#7fd18b}
.t.blocker{background:#3d1a1a;color:#ff8f8f}.t.decision{background:#1c2c40;color:#8ec1ff}
.t.question{background:#2e2340;color:#c8a6ff}.t.system{background:#20242e;color:#7b8494}
.b{padding:10px 12px;white-space:pre-wrap;word-wrap:break-word}
.f{padding:4px 12px 8px;font-size:11px;color:#6b7280;font-family:ui-monospace,monospace}
</style>
HEAD
    printf '<header><h1>Agent group chat</h1><span>rendered %s · snapshot; run render to refresh</span></header>\n<main>\n' "$(now_iso)"
    local ty
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      ty=$(field "$f" type)
      meta="$(msg_id "$f")"
      [ -n "$(field "$f" files)" ] && meta="$meta · files: $(field "$f" files)"
      printf '<div class="m"><div class="h"><span class="t %s">%s</span><span class="who">%s</span><span class="to">-> %s</span><span class="ts">%s</span></div><div class="b">%s</div><div class="f">%s</div></div>\n' \
        "$ty" "$ty" "$(field "$f" from | esc_html)" "$(field "$f" to | esc_html)" \
        "$(field "$f" ts)" "$(body_of "$f" | esc_html)" "$(printf '%s' "$meta" | esc_html)"
    done <<< "$(all_msgs)"
    printf '</main>\n'
  } > "$htmlt"
  mv "$htmlt" "$html"
}

# -------------------------------------------------------------------- brief

# Paste-ready onboarding prompt for a fresh agent terminal.
cmd_brief() {
  local as="" role=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --as)   as="${2:-}"; shift 2 ;;
      --role) role="${2:-}"; shift 2 ;;
      *) die "brief: unknown argument '$1'" ;;
    esac
  done
  [ -n "$as" ] || die "brief: --as <agent> is required"
  validate_agent "$as"
  require_root
  local gc joincmd quoted_as quoted_role quoted_root
  gc="$(cd "$(dirname "$0")" && pwd -P)/$(basename "$0")"
  printf -v gc '%q' "$gc"
  printf -v quoted_as '%q' "$as"
  printf -v quoted_role '%q' "$role"
  printf -v quoted_root '%q' "$ROOT"
  joincmd="$gc join --as $quoted_as"
  [ -n "$role" ] && joincmd="$joincmd --role $quoted_role"
  cat <<EOF
Use the \$agent-groupchat skill. You are agent "$as"${role:+ (role: $role)}, working alongside
other coding agents in this same working tree. Coordinate through the shared board.

Board CLI: $gc
Board dir: $ROOT

Start now:
export GROUPCHAT_DIR=$quoted_root
1. $joincmd
2. $gc board
3. Before editing any file: $gc post --as $as --type claim --task <short-id> --files "path/a,path/b" "what and why"
   If board shows the file already claimed, negotiate in chat instead of editing.
4. Save the claim id printed by post. When finished: $gc post --as $as --type done --re <claim-message-id> "what changed, what to verify"
5. Read messages with $gc read at work boundaries. When your assignment is complete and no response is outstanding, report completion and exit.

Never edit another agent's message, CHAT.md, or chat.html.
EOF
}

# --------------------------------------------------------------------- main

usage() {
  cat <<EOF
groupchat.sh $VERSION - shared append-only chat board for concurrent coding agents

  init    [--topic TEXT] [--dir PATH]
  join    --as NAME [--role TEXT]
  post    --as NAME [--to NAME|all] [--type TYPE] [--re ID] [--task ID] [--files a,b] "body"
          (body "-" reads stdin)
  read    [--all]                   latest 20 messages, or full history
  board   open claims, file collisions, recent done
  render  generate optional CHAT.md and chat.html snapshots
  brief   --as NAME [--role TEXT]     paste-ready onboarding prompt

TYPE: msg question answer status claim done decision blocker review handoff system
EOF
}

[ $# -gt 0 ] || { usage; exit 0; }
cmd="$1"; shift
case "$cmd" in
  init)    cmd_init "$@" ;;
  join)    cmd_join "$@" ;;
  post)    cmd_post "$@" ;;
  read)    require_root; cmd_read "$@" ;;
  board)   cmd_board "$@" ;;
  render)  cmd_render "$@" ;;
  brief)   cmd_brief "$@" ;;
  -h|--help|help) usage ;;
  --version) printf '%s\n' "$VERSION" ;;
  *) die "unknown command '$cmd' (try --help)" ;;
esac
