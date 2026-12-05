#!/usr/bin/env bash
# Run one Codex job for Claude Code and keep its files in <repo>/.codex-runs/.
# Usage is in README.md next to this file; the workflow around it is in ../SKILL.md.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
usage: run.sh read|write|write-net <task> [options] [codex args...]   reads the brief .codex-runs/<task>.md
       run.sh review <task> --uncommitted|--base <branch>|--commit <sha> [options] [codex args...]
       run.sh resume <task> [options] [codex args...] < follow-up prompt
options: --level normal|hard|hardest   (default normal; resume keeps the recorded level)
         --speed standard|fast|ultrafast  (default standard; ultrafast only at level normal)
         --session <session id>        read/write/write-net: continue that existing session
         --fork <session id>           read/write/write-net: continue a copy of that session
EOF
  exit 2
}

[ $# -ge 2 ] || usage
mode=$1 task=$2
shift 2
case $mode in read | write | write-net | review | resume) ;; *) usage ;; esac
[[ $task =~ ^[A-Za-z0-9_-]+$ ]] || { echo "run.sh: task name must match [A-Za-z0-9_-]+" >&2; exit 2; }

# Split our options from the args that go to codex unchanged.
level='' speed='' session='' fork='' pass=()
while [ $# -gt 0 ]; do
  case $1 in
    --level | --speed | --session | --fork)
      [ $# -ge 2 ] || usage
      case $1 in --level) level=$2 ;; --speed) speed=$2 ;; --session) session=$2 ;; --fork) fork=$2 ;; esac
      shift 2
      ;;
    *) pass+=("$1"); shift ;;
  esac
done
set -- ${pass[@]+"${pass[@]}"}
case $mode in review | resume) [ -z "$session$fork" ] || usage ;; esac
[ -z "$session" ] || [ -z "$fork" ] || usage

skill_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(git rev-parse --show-toplevel)
runs="$root/.codex-runs"
brief="$runs/$task.md" log="$runs/$task.log" out="$runs/$task.out.md" state="$runs/$task.session"
mkdir -p "$runs"
# Keeps briefs and logs out of commits and out of `review --uncommitted`.
[ -e "$runs/.gitignore" ] || printf '*\n' > "$runs/.gitignore"

state_value() { sed -n "s/^$1=//p" "$state"; }
write_state() {
  printf 'id=%s\nmode=%s\nworkdir=%s\nmodel=%s\neffort=%s\ntier=%s\n' \
    "$id" "$run_mode" "$workdir" "$model" "$effort" "$tier" > "$state"
}

# Sandbox and search settings for a mode. resume reapplies them because
# `codex exec resume` does not keep the sandbox of the original run.
mode_flags() {
  case $1 in
    read | review) flags=(-c 'sandbox_mode="read-only"' -c 'web_search="live"') ;;
    write) flags=(-c 'sandbox_mode="workspace-write"') ;;
    write-net) flags=(-c 'sandbox_mode="workspace-write"' -c 'sandbox_workspace_write.network_access=true') ;;
    *) usage ;;
  esac
}

# The user's model policy. resume reapplies the recorded values because
# `codex exec resume` otherwise falls back to the config's model and effort.
if [ "$mode" = resume ]; then
  [ -f "$state" ] || { echo "run.sh: no session recorded for $task ($state)" >&2; exit 2; }
  model=$(state_value model) effort=$(state_value effort) tier=$(state_value tier)
else
  model='' effort='' tier=''
  level=${level:-normal} speed=${speed:-standard}
fi
case $level in
  '') ;;
  normal) model=gpt-6.2-sol effort=high ;;
  hard) model=gpt-6.2-astra effort=high ;;
  hardest) model=gpt-6.2-astra effort=max ;;
  *) usage ;;
esac
case $speed in
  '') ;;
  standard) tier=default ;;
  fast) tier=priority ;;
  ultrafast) tier=ultrafast ;;
  *) usage ;;
esac
if [ "$tier" = ultrafast ] && [ "$model" != gpt-6.2-sol ]; then
  echo "run.sh: ultrafast is only available on gpt-6.2-sol (level normal)" >&2
  exit 2
fi

common=(-c "developer_instructions=$(cat "$skill_dir/codex-instructions.md")" -o "$out")
[ -z "$model" ] || common+=(-m "$model")
[ -z "$effort" ] || common+=(-c "model_reasoning_effort=\"$effort\"")
[ -z "$tier" ] || common+=(-c "service_tier=\"$tier\"")

if [ "$mode" = resume ]; then
  id=$(state_value id) run_mode=$(state_value mode) workdir=$(state_value workdir)
  mode_flags "$run_mode"
  cd "$workdir" 2> /dev/null || { echo "run.sh: $workdir no longer exists; start a new task instead" >&2; exit 2; }
  printf '\n----- resume %s\n' "$(date '+%F %T')" >> "$log"
  rm -f "$out" # a failed run must not leave the previous answer looking current
  set +e
  codex exec resume "${flags[@]}" "${common[@]}" "$@" "$id" - 2>> "$log"
  status=$?
  set -e
  write_state # a changed --level or --speed carries over to later resumes
else
  mode_flags "$mode"
  [ ! -e "$state" ] || { echo "run.sh: $task already has a session; use resume, or pick a new task name" >&2; exit 2; }
  cd "$root"
  [ "$mode" = review ] || [ -f "$brief" ] || { echo "run.sh: write the brief to $brief first" >&2; exit 2; }
  rm -f "$out"
  set +e
  if [ "$mode" = review ]; then
    codex exec review "${flags[@]}" "${common[@]}" "$@" < /dev/null 2> "$log"
  elif [ -n "$session" ]; then
    codex exec resume "${flags[@]}" "${common[@]}" "$@" "$session" - < "$brief" 2> "$log"
  elif [ -n "$fork" ]; then
    codex exec fork "${flags[@]}" "${common[@]}" "$@" "$fork" - < "$brief" 2> "$log"
  else
    codex exec "${flags[@]}" "${common[@]}" "$@" - < "$brief" 2> "$log"
  fi
  status=$?
  set -e
  id=$(sed -n 's/^session id: //p' "$log" | sed -n 1p)
  workdir=$(sed -n 's/^workdir: //p' "$log" | sed -n 1p)
  workdir=${workdir:-$root} run_mode=$mode
  [ -z "$id" ] || write_state
fi

[ -s "$out" ] || out='(none)'
printf '\n[run.sh] exit=%s answer=%s log=%s model=%s effort=%s tier=%s\n' \
  "$status" "$out" "$log" "${model:-config}" "${effort:-config}" "${tier:-config}"
if [ "$workdir" != "$root" ]; then
  printf '[run.sh] worktree=%s\n' "$workdir"
fi
if [ "$status" -ne 0 ]; then
  printf '[run.sh] last log lines:\n'
  tail -n 15 "$log"
fi
exit "$status"
