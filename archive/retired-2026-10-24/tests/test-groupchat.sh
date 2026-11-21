#!/usr/bin/env bash
set -euo pipefail

gc="$(cd "$(dirname "$0")/../skills/agent-groupchat/scripts" && pwd)/groupchat.sh"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/groupchat-test.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
export GROUPCHAT_DIR="$scratch/board with spaces"
run() { bash "$gc" "$@"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
reject() { if run "$@" >"$scratch/out" 2>"$scratch/err"; then fail "accepted: $*"; fi; }

run init --dir "$GROUPCHAT_DIR" --topic 'Coordinate parser work' >/dev/null
cp "$GROUPCHAT_DIR/CHARTER.md" "$scratch/charter"
reject join --as ../CHARTER.md
cmp "$GROUPCHAT_DIR/CHARTER.md" "$scratch/charter"
run join --as alice --role parser >/dev/null

# A completion must not clear another owner's claim or a reused task label.
a=$(run post --as alice --type claim --task fix --files src/a.ts 'Alice claim')
b=$(run post --as bob --type claim --task fix --files src/b.ts 'Bob claim')
reject post --as bob --type done --re "$a" 'Wrong owner'
reject post --as alice --type done --task fix 'Ambiguous completion'
reject post --as alice --type done --re "$a" --task other 'Wrong task'
run post --as alice --type done --re "$a" 'Alice done' >/dev/null
board=$(run board)
[[ "$board" != *"claim: $a"* ]] || fail 'closed claim is still open'
[[ "$board" == *"claim: $b"* ]] || fail 'other owner lost claim'
a2=$(run post --as alice --type claim --task fix --files src/c.ts 'New Alice claim')
[[ "$(run board)" == *"claim: $a2"* ]] || fail 'reused task lost claim'
run post --as carol --type claim --files src/b.ts 'Conflicting claim' >"$scratch/id" 2>"$scratch/warning"
[[ "$(<"$scratch/warning")" == *'src/b.ts <- claimed by bob'* ]] || fail 'missing collision warning'
run post --as dave --type claim --files src/b.tsx 'Different file' >/dev/null
collision=$(run board | grep 'src/b.ts claimed by:')
[[ "$collision" == *bob* && "$collision" == *carol* && "$collision" != *dave* ]] || fail 'collision owners matched a path prefix'

# New posts need no renderer and do not overwrite each other's message files.
before=$(find "$GROUPCHAT_DIR/messages" -name '*.md' | wc -l)
pids=()
for i in {1..20}; do
  run post --as "worker$i" "message-$i" >"$scratch/post-$i" &
  pids+=("$!")
done
for pid in "${pids[@]}"; do wait "$pid"; done
after=$(find "$GROUPCHAT_DIR/messages" -name '*.md' | wc -l)
[[ $((after-before)) -eq 20 ]] || fail 'lost parallel messages'
for i in {1..20}; do
  id=$(<"$scratch/post-$i")
  [[ -f "$GROUPCHAT_DIR/messages/$id.md" ]] || fail 'missing published id'
  grep -qx "message-$i" "$GROUPCHAT_DIR/messages/$id.md" || fail 'message overwritten'
done
[[ ! -e "$GROUPCHAT_DIR/chat.html" ]] || fail 'post rendered automatically'
[[ ! -e "$GROUPCHAT_DIR/cursors" ]] || fail 'cursor storage created'
run read >"$scratch/read1"
run read >"$scratch/read2"
cmp "$scratch/read1" "$scratch/read2"
[[ $(grep -c '^id: ' "$scratch/read1") -eq 20 ]] || fail 'read window is not 20 messages'
run render >/dev/null
[[ -s "$GROUPCHAT_DIR/CHAT.md" && -s "$GROUPCHAT_DIR/chat.html" ]] || fail 'missing snapshots'
for i in {1..20}; do
  grep -q ">message-$i</div>" "$GROUPCHAT_DIR/chat.html" || fail 'snapshot missing message'
done
for removed in sync changes watch who; do reject "$removed"; done

# Existing task-only completions close earlier claims by that owner only.
export GROUPCHAT_DIR="$scratch/history"
run init --dir "$GROUPCHAT_DIR" >/dev/null
legacy() {
  printf -- '---\nid: %s\nfrom: %s\ntype: %s\ntask: fix\nfiles: src/a.ts\n---\n\nlegacy\n' \
    "$1" "$2" "$3" > "$GROUPCHAT_DIR/messages/$1.md"
}
legacy 20260101-00--alice alice claim
legacy 20260101-01--bob bob claim
legacy 20260101-02--alice alice done
legacy 20260101-03--alice alice claim
board=$(run board)
[[ "$board" != *'claim: 20260101-00--alice'* ]] || fail 'legacy completion not recognized'
[[ "$board" == *'claim: 20260101-01--bob'* ]] || fail 'legacy completion closed other owner'
[[ "$board" == *'claim: 20260101-03--alice'* ]] || fail 'legacy completion closed later claim'
printf 'groupchat tests passed: claim ownership/reuse, legacy history, collisions, 20 concurrent posts, repeatable reads, snapshots, removed commands\n'
