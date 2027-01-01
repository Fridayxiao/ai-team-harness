#!/usr/bin/env bash
set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_HOME="${SKILLS_HOME:-$HOME/.agents/skills}"
SKILLS_ARCHIVE_HOME="${SKILLS_ARCHIVE_HOME:-$(dirname "$SKILLS_HOME")/skills-archive}"

mkdir -p "$SKILLS_HOME"

retired_skills=(
  "agent-groupchat"
  "clarify-and-reuse"
  "codebase-advisor"
  "codex"
  "consultation-brief"
  "delivery-loop"
  "idea2implement"
  "improve"
  "musk-5-step"
  "redesign-existing-projects"
  "reuse-opportunity-review"
  "review-animations"
  "verification-before-completion"
  "wait-what"
  "write-handoff"
)

for skill_name in "${retired_skills[@]}"; do
  archive_root="$SKILLS_ARCHIVE_HOME/retired-2026-08-25"
  if [ "$skill_name" = "musk-5-step" ]; then
    archive_root="$SKILLS_ARCHIVE_HOME/retired-2026-09-04"
  elif [ "$skill_name" = "redesign-existing-projects" ] || [ "$skill_name" = "codebase-advisor" ] || [ "$skill_name" = "consultation-brief" ] || [ "$skill_name" = "reuse-opportunity-review" ] || [ "$skill_name" = "review-animations" ]; then
    archive_root="$SKILLS_ARCHIVE_HOME/retired-2026-11-12"
  elif [ "$skill_name" = "codex" ]; then
    archive_root="$SKILLS_ARCHIVE_HOME/retired-2026-12-01"
  elif [ "$skill_name" = "wait-what" ]; then
    archive_root="$SKILLS_ARCHIVE_HOME/retired-2027-01-01"
  elif [ "$skill_name" = "agent-groupchat" ]; then
    archive_root="$SKILLS_ARCHIVE_HOME/retired-2026-10-24"
  fi
  target="$SKILLS_HOME/$skill_name"
  [ -e "$target" ] || [ -L "$target" ] || continue

  mkdir -p "$archive_root"
  archived_target="$archive_root/$skill_name"
  if [ -e "$archived_target" ] || [ -L "$archived_target" ]; then
    archived_target="$archive_root/$skill_name-$(date +%Y%m%d-%H%M%S)"
  fi

  mv "$target" "$archived_target"
  printf 'archived %s -> %s\n' "$skill_name" "$archived_target"
done

count=0
for skill_dir in "$HARNESS_DIR/skills"/*; do
  [ -d "$skill_dir" ] || continue
  [ -f "$skill_dir/SKILL.md" ] || continue
  skill_name="$(basename "$skill_dir")"
  target="$SKILLS_HOME/$skill_name"
  rm -rf "$target"
  cp -R "$skill_dir" "$target"
  printf 'installed %s -> %s\n' "$skill_name" "$target"
  count=$((count + 1))
done

printf 'installed %s skills to %s\n' "$count" "$SKILLS_HOME"
