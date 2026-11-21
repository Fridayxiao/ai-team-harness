#!/usr/bin/env bash
# Replace every upstream-sourced skill with the copy on its repository's default
# branch, and record the commit in upstream-skills.tsv. Copies are verbatim.
# A skill whose upstream path no longer exists is left untouched and reported;
# the script then exits 1 so the removal or rename gets a deliberate decision.
# Review the result with `git diff`, then run verify-harness.sh and the installer.
set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCES="$HARNESS_DIR/upstream-skills.tsv"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
next="$work/upstream-skills.tsv"
missing=0

# Fetch every repository before touching skills/, so a network failure leaves
# the harness and upstream-skills.tsv unchanged.
while IFS=$'\t' read -r skill repo _; do
  [ "$skill" = "skill" ] && continue
  clone="$work/repos/${repo//\//__}"
  if [ ! -d "$clone" ]; then
    git clone --quiet --depth 1 "https://github.com/$repo.git" "$clone"
  fi
done < "$SOURCES"

while IFS=$'\t' read -r skill repo path pinned; do
  if [ "$skill" = "skill" ]; then
    printf '%s\t%s\t%s\t%s\n' "$skill" "$repo" "$path" "$pinned" >> "$next"
    continue
  fi

  clone="$work/repos/${repo//\//__}"
  commit="$(git -C "$clone" rev-parse HEAD)"

  if [ ! -f "$clone/$path/SKILL.md" ]; then
    printf 'upstream removed or moved: %s (%s/%s at %s)\n' "$skill" "$repo" "$path" "${commit:0:7}" >&2
    printf '%s\t%s\t%s\t%s\n' "$skill" "$repo" "$path" "$pinned" >> "$next"
    missing=1
    continue
  fi

  target="$HARNESS_DIR/skills/$skill"
  if [ ! -d "$target" ]; then
    printf 'added     %s (%s)\n' "$skill" "${commit:0:7}"
  elif ! diff -rq "$clone/$path" "$target" > /dev/null; then
    printf 'updated   %s (%s -> %s)\n' "$skill" "${pinned:0:7}" "${commit:0:7}"
  fi
  rm -rf "$target"
  cp -R "$clone/$path" "$target"
  printf '%s\t%s\t%s\t%s\n' "$skill" "$repo" "$path" "$commit" >> "$next"
done < "$SOURCES"

cp "$next" "$SOURCES"

exit "$missing"
