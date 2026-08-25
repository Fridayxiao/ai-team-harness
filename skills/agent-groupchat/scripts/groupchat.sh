#!/usr/bin/env bash
# groupchat.sh - append-only shared chat board for concurrently running coding agents.
#
# Storage layout (created by `init`, discovered by walking up from $PWD):
#   .groupchat/
#     CHARTER.md              pinned goal, roster, and rules (hand-edited)
#     messages/<ts>-<seq>--<from>.md     one file per message, never modified
#     cursors/<agent>         last message id each agent has read
#     CHAT.md                 generated transcript
#     chat.html               generated auto-refreshing view
#
# Concurrency model: every writer only ever creates a new file, so simultaneous
# posts cannot clobber each other. Each agent owns exactly one cursor file.
# Generated views are written to a temp file and renamed atomically.
#
# Git is used deliberately but sparingly. It is NOT the message transport:
# concurrent commits contend on index.lock and chat commits would pollute code
# history. Instead git provides (1) a branch/HEAD stamp on every message so
# claims and reviews anchor to an exact code state, (2) `changes` to diff the
# tree against the state a past message was written at, and (3) an opt-in
# `sync` that commits only the board directory.

set -euo pipefail

VERSION="1.0.0"
DIRNAME=".groupchat"

# ---------------------------------------------------------------- utilities

die() { printf 'groupchat: %s\n' "$*" >&2; exit 1; }

now_iso()   { date -u +%Y-%m-%dT%H:%M:%SZ; }
now_stamp() { date -u +%Y%m%dT%H%M%SZ; }

# Suffix that breaks ties inside one second. The two-digit prefix counts
# messages already stamped with this second, so same-second arrivals usually
# keep arrival order; the random tail keeps two racing writers from colliding.
seq_id() {
  local n=0
  n=$(find "$MSGDIR" -maxdepth 1 -name "$1-*.md" 2>/dev/null | wc -l | tr -d ' ')
  printf '%02d%03x' "$((n % 100))" "$(( (RANDOM ^ $$) % 4096 ))"
}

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
  MSGDIR="$ROOT/messages"; CURDIR="$ROOT/cursors"
}

git_branch() { git rev-parse --abbrev-ref HEAD 2>/dev/null || true; }
git_head()   { git rev-parse --short HEAD 2>/dev/null || true; }

# Read one frontmatter field from a message file.
field() { sed -n "s/^$2: //p" "$1" | head -1; }

# Print the message body: everything after the closing --- of the frontmatter,
# with the separator blank line trimmed.
# Only the first two --- lines are delimiters; a horizontal rule in the body survives.
body_of() { awk 'BEGIN{n=0;started=0} n<2 && /^---$/{n++; next} n>=2{if(!started && $0==""){next} started=1; print}' "$1"; }

esc_html() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

# All message files, oldest first. Filenames start with a UTC stamp, so lexical
# order is chronological order.
all_msgs() { find "$MSGDIR" -maxdepth 1 -name '*.md' 2>/dev/null | sort; }

msg_id() { basename "$1" .md; }

find_msg() {  # find_msg <id-or-prefix> -> path
  local hit; hit=$(all_msgs | grep -F "$1" | head -1 || true)
  [ -n "$hit" ] || die "no message matching '$1'"
  printf '%s\n' "$hit"
}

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
  mkdir -p "$root/messages" "$root/cursors"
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
  cat >"$root/.gitignore" <<'EOF'
CHAT.md
chat.html
cursors/
.render.lock/
.render.pending
*.tmp
EOF
  ROOT="$root" MSGDIR="$root/messages" CURDIR="$root/cursors" cmd_render >/dev/null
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
  case "$from" in
    *[!A-Za-z0-9_-]*|*--*) die "post: agent name must be [A-Za-z0-9_-] with no '--' (got '$from')" ;;
  esac
  case "$type" in
    msg|question|answer|status|claim|done|decision|blocker|review|handoff|system) ;;
    *) die "post: unknown --type '$type' (msg question answer status claim done decision blocker review handoff system)" ;;
  esac
  if [ -z "$body" ] || [ "$body" = "-" ]; then body=$(cat); fi
  [ -n "$body" ] || die "post: empty body"
  [ "$type" = "claim" ] && [ -z "$files" ] && \
    printf 'groupchat: warning - claim without --files cannot be collision-checked\n' >&2

  require_root
  local id file br hd stamp
  br=$(git_branch); hd=$(git_head)
  stamp=$(now_stamp)
  # seq before author so lexical filename order is arrival order, not name order
  id="${stamp}-$(seq_id "$stamp")--${from}"
  file="$MSGDIR/$id.md"
  {
    printf -- '---\n'
    printf 'id: %s\n' "$id"
    printf 'from: %s\n' "$from"
    printf 'to: %s\n' "$to"
    printf 'type: %s\n' "$type"
    printf 'ts: %s\n' "$(now_iso)"
    [ -n "$br" ]    && printf 'branch: %s\n' "$br"
    [ -n "$hd" ]    && printf 'head: %s\n' "$hd"
    [ -n "$re" ]    && printf 're: %s\n' "$re"
    [ -n "$task" ]  && printf 'task: %s\n' "$task"
    [ -n "$files" ] && printf 'files: %s\n' "$files"
    printf -- '---\n\n'
    printf '%s\n' "$body"
  } > "$file.tmp"
  mv "$file.tmp" "$file"
  cmd_render >/dev/null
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
  require_root
  # New members start at the end of history: read the charter, not 200 old messages.
  local last; last=$(all_msgs | tail -1 || true)
  [ -n "$last" ] && msg_id "$last" > "$CURDIR/$as"
  cmd_post --as "$as" --type system "joined as **$as**${role:+ - $role}" >/dev/null
  printf '%s joined. Charter:\n\n' "$as"
  cat "$ROOT/CHARTER.md"
  printf '\n'
  cmd_board
}

# --------------------------------------------------------------------- read

cmd_read() {
  local as="" all=0 peek=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --as)   as="${2:-}"; shift 2 ;;
      --all)  all=1; shift ;;
      --peek) peek=1; shift ;;
      *) die "read: unknown argument '$1'" ;;
    esac
  done
  [ -n "$as" ] || die "read: --as <agent> is required"
  require_root

  local cursor="" cfile="$CURDIR/$as"
  [ "$all" -eq 0 ] && [ -f "$cfile" ] && cursor=$(cat "$cfile")

  local newest="" count=0 f id from to type ts extra
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    id=$(msg_id "$f")
    [ -n "$cursor" ] && [ ! "$id" \> "$cursor" ] && continue
    newest="$id"
    from=$(field "$f" from)
    [ "$from" = "$as" ] && continue   # you already know what you said
    to=$(field "$f" to); type=$(field "$f" type); ts=$(field "$f" ts)
    count=$((count+1))
    printf '### [%s] %s -> %s  (%s)\n' "$type" "$from" "$to" "$ts"
    printf 'id: %s' "$id"
    extra=$(field "$f" head); [ -n "$extra" ] && printf '  @%s' "$extra"
    printf '\n'
    for k in re task files; do
      extra=$(field "$f" "$k"); [ -n "$extra" ] && printf '%s: %s\n' "$k" "$extra"
    done
    printf '\n'; body_of "$f"; printf '\n'
  done <<< "$(all_msgs)"

  if [ "$peek" -eq 0 ] && [ -n "$newest" ]; then printf '%s\n' "$newest" > "$cfile"; fi
  [ "$count" -eq 0 ] && printf 'No new messages.\n'
  return 0
}

# -------------------------------------------------------------------- watch

cmd_watch() {
  local as="" timeout=300 interval=5
  while [ $# -gt 0 ]; do
    case "$1" in
      --as)       as="${2:-}"; shift 2 ;;
      --timeout)  timeout="${2:-}"; shift 2 ;;
      --interval) interval="${2:-}"; shift 2 ;;
      *) die "watch: unknown argument '$1'" ;;
    esac
  done
  [ -n "$as" ] || die "watch: --as <agent> is required"
  require_root
  local waited=0 out
  while :; do
    out=$(cmd_read --as "$as")
    if [ "$out" != "No new messages." ]; then printf '%s\n' "$out"; return 0; fi
    if [ "$waited" -ge "$timeout" ]; then
      printf 'No new messages after %ss.\n' "$timeout"; return 0
    fi
    sleep "$interval"; waited=$((waited+interval))
  done
}

# ------------------------------------------------------- claims and the board

# Emit "task|owner|ts|files|headline" for every claim without a matching done.
open_claims() {
  local f type task dones=() line
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    [ "$(field "$f" type)" = "done" ] || continue
    task=$(field "$f" task); [ -n "$task" ] || task=$(field "$f" re)
    [ -n "$task" ] && dones+=("$task")
  done <<< "$(all_msgs)"

  while IFS= read -r f; do
    [ -n "$f" ] || continue
    type=$(field "$f" type); [ "$type" = "claim" ] || continue
    task=$(field "$f" task); [ -n "$task" ] || task=$(msg_id "$f")
    if [ "${#dones[@]}" -gt 0 ] && printf '%s\n' "${dones[@]}" | grep -qxF "$task"; then continue; fi
    line="$task|$(field "$f" from)|$(field "$f" ts)|$(field "$f" files)|$(body_of "$f" | head -1)"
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
        "$(printf '%s' "$c" | cut -d'|' -f5)"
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
      # index(), not a regex match: paths contain '.' and '/'.
      printf -- '- %s claimed by: %s\n' "$p" \
        "$(printf '%s\n' "$claims" | awk -F'|' -v p="$p" 'index($4,p) {printf "%s ", $2}')"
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

# ---------------------------------------------------------------------- who

cmd_who() {
  require_root
  local agents; agents=$(all_msgs | while IFS= read -r f; do [ -n "$f" ] && field "$f" from; done | sort -u)
  [ -n "$agents" ] || { printf '(nobody has posted yet)\n'; return 0; }
  printf '%-14s %-22s %-18s %s\n' "AGENT" "LAST POSTED" "BRANCH@HEAD" "UNREAD"
  local a last br cursor unread f i
  while IFS= read -r a; do
    [ -n "$a" ] || continue
    last=""; br=""
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      [ "$(field "$f" from)" = "$a" ] || continue
      last=$(field "$f" ts); br="$(field "$f" branch)@$(field "$f" head)"
    done <<< "$(all_msgs)"
    cursor=""; [ -f "$CURDIR/$a" ] && cursor=$(cat "$CURDIR/$a")
    unread=$(all_msgs | while IFS= read -r f; do
      [ -n "$f" ] || continue
      i=$(msg_id "$f")
      [ -n "$cursor" ] && [ ! "$i" \> "$cursor" ] && continue
      [ "$(field "$f" from)" = "$a" ] && continue
      echo x
    done | wc -l | tr -d ' ')
    printf '%-14s %-22s %-18s %s\n' "$a" "${last:--}" "${br:--}" "$unread"
  done <<< "$agents"
}

# ------------------------------------------------------------------ changes

# What has the tree done since a given message was posted? Uses the head stamp
# that `post` recorded, so "show me what changed since api-agent said done" is
# one command instead of archaeology.
cmd_changes() {
  local since="" stat=1
  while [ $# -gt 0 ]; do
    case "$1" in
      --since) since="${2:-}"; shift 2 ;;
      --full)  stat=0; shift ;;
      *) die "changes: unknown argument '$1'" ;;
    esac
  done
  [ -n "$since" ] || die "changes: --since <message-id> is required"
  require_root
  git rev-parse --git-dir >/dev/null 2>&1 || die "changes: not inside a git repository"
  local f hd; f=$(find_msg "$since"); hd=$(field "$f" head)
  [ -n "$hd" ] || die "changes: message $since has no head stamp (posted outside a git repo)"
  git cat-file -e "$hd^{commit}" 2>/dev/null || die "changes: commit $hd is not in this repository"
  printf 'Since %s (%s by %s, at %s)\n\n' "$(msg_id "$f")" "$(field "$f" type)" "$(field "$f" from)" "$hd"
  # Exclude the board itself: agents want code changes, not chat traffic.
  local repo rel; repo=$(git rev-parse --show-toplevel)
  rel="${ROOT#"$repo"/}"
  if [ "$stat" -eq 1 ]; then git diff --stat "$hd" -- . ":(top,exclude)$rel"
  else git diff "$hd" -- . ":(top,exclude)$rel"; fi
  printf '\nUncommitted:\n'; git status --short -- . ":(top,exclude)$rel" || true
}

# --------------------------------------------------------------------- sync

# Opt-in board replication for cross-machine teams. Commits ONLY the board
# directory using pathspec-limited commit, so an agent's in-progress code edits
# are never swept into the commit.
cmd_sync() {
  require_root
  local repo; repo=$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null) \
    || die "sync: board is not inside a git repository"
  local paths="$ROOT/messages $ROOT/CHARTER.md"
  if [ -n "$(git -C "$repo" status --porcelain -- $paths)" ]; then
    git -C "$repo" add -- $paths
    git -C "$repo" commit -q -m "groupchat: board update $(now_iso)" -- $paths
    printf 'committed board update\n'
  else
    printf 'board already committed\n'
  fi
  if git -C "$repo" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
    local n=0
    until git -C "$repo" pull --rebase -q && git -C "$repo" push -q; do
      n=$((n+1)); [ "$n" -ge 3 ] && die "sync: push failed after 3 attempts"
      sleep 2
    done
    printf 'synced with upstream\n'
  else
    printf 'no upstream configured; local commit only\n'
  fi
}

# ------------------------------------------------------------------- render

# Rendering is the one operation several processes may run at once, and it is
# the only place with shared mutable output. Two guards:
#   1. Per-process temp filenames, so no writer can mv another writer's file.
#   2. A mkdir lock plus a pending flag, so renders serialize and the LAST
#      render always sees the LAST message. Without the flag, a slow renderer
#      could publish a stale view and nothing would correct it until the next
#      post; with it, the lock holder re-renders while work keeps arriving.
cmd_render() {
  require_root
  local lock="$ROOT/.render.lock" pending="$ROOT/.render.pending" tries=0

  : > "$pending"
  while [ -f "$pending" ] && [ "$tries" -lt 5 ]; do
    tries=$((tries+1))
    if mkdir "$lock" 2>/dev/null; then
      rm -f "$pending"
      render_now
      rmdir "$lock" 2>/dev/null || true
      # A post that landed while we rendered re-sets the flag; loop and cover it.
    else
      # Someone else holds the lock and will see our flag. Unless that holder
      # died mid-render, in which case break the lock and take over.
      if [ -n "$(find "$lock" -maxdepth 0 -mmin +1 2>/dev/null)" ]; then
        rm -rf "$lock"
        continue
      fi
      break
    fi
  done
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
      meta="$(msg_id "$f")"
      [ -n "$(field "$f" head)" ]  && meta="$meta · $(field "$f" branch)@$(field "$f" head)"
      [ -n "$(field "$f" files)" ] && meta="$meta · files: $(field "$f" files)"
      printf '\n<sub>%s</sub>\n\n' "$meta"
    done <<< "$(all_msgs)"
  } > "$mdt"
  mv "$mdt" "$md"

  {
    cat <<'HEAD'
<!doctype html>
<meta charset="utf-8">
<meta http-equiv="refresh" content="5">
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
    printf '<header><h1>Agent group chat</h1><span>rendered %s · auto-refresh 5s</span></header>\n<main>\n' "$(now_iso)"
    local ty
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      ty=$(field "$f" type)
      meta="$(msg_id "$f")"
      [ -n "$(field "$f" head)" ]  && meta="$meta · $(field "$f" branch)@$(field "$f" head)"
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
  require_root
  local gc joincmd
  gc="$(cd "$(dirname "$0")" && pwd -P)/$(basename "$0")"
  joincmd="$gc join --as $as"
  [ -n "$role" ] && joincmd="$joincmd --role \"$role\""
  cat <<EOF
Use the \$agent-groupchat skill. You are agent "$as"${role:+ (role: $role)}, working alongside
other coding agents in this same working tree. Coordinate through the shared board.

Board CLI: $gc
Board dir: $ROOT

Start now:
1. $joincmd
2. $gc board
3. Before editing any file: $gc post --as $as --type claim --task <short-id> --files "path/a,path/b" "what and why"
   If board shows the file already claimed, negotiate in chat instead of editing.
4. When finished: $gc post --as $as --type done --task <short-id> "what changed, what to verify"
5. Between units of work: $gc watch --as $as --timeout 300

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
  read    --as NAME [--all] [--peek]
  watch   --as NAME [--timeout 300] [--interval 5]
  board   open claims, file collisions, recent done
  who     agents, last post, branch@head, unread count
  changes --since MSG_ID [--full]     diff the tree against that message's code state
  sync    commit (and push) the board directory only
  render  regenerate CHAT.md and chat.html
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
  watch)   cmd_watch "$@" ;;
  board)   cmd_board "$@" ;;
  who)     cmd_who "$@" ;;
  changes) cmd_changes "$@" ;;
  sync)    cmd_sync "$@" ;;
  render)  cmd_render "$@" ;;
  brief)   cmd_brief "$@" ;;
  -h|--help|help) usage ;;
  --version) printf '%s\n' "$VERSION" ;;
  *) die "unknown command '$cmd' (try --help)" ;;
esac
