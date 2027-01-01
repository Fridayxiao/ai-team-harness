#!/usr/bin/env bash
set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

expected_skills=(
  "skills/code-review"
  "skills/grill-with-docs"
  "skills/implement"
  "skills/implement-spec"
  "skills/setup-matt-pocock-skills"
  "skills/to-spec"
  "skills/to-tickets"
  "skills/triage"
  "skills/wayfinder"
  "skills/animation-vocabulary"
  "skills/codebase-design"
  "skills/design-taste-frontend"
  "skills/diagnosing-bugs"
  "skills/engineering"
  "skills/domain-modeling"
  "skills/emil-design-eng"
  "skills/choreograph"
  "skills/gestures"
  "skills/improve-animations"
  "skills/pick-ui-library"
  "skills/grilling"
  "skills/handoff"
  "skills/improve-codebase-architecture"
  "skills/pr"
  "skills/prototype"
  "skills/pr-readiness"
  "skills/receiving-code-review"
  "skills/reframe"
  "skills/research"
  "skills/retro"
  "skills/set-goal"
  "skills/i-learn"
  "skills/sync-up"
  "skills/teams"
  "skills/show-me"
  "skills/tdd"
  "skills/teach"
  "skills/unslop"
  "skills/sharpen"
  "skills/why"
  "skills/benchmark-checklist"
  "skills/how"
  "skills/blast-radius"
  "skills/correct"
  "skills/statechart"
  "skills/create-verification-skill"
  "skills/typescript-best-practices"
  "skills/writing-for-agents"
  "skills/to-questionnaire"
  "skills/web-design-guidelines"
)

expected_docs=(
  "README.md"
  "docs/manifest.md"
  "upstream-skills.tsv"
  "instructions/CLAUDE.md"
  "instructions/AGENTS.md"
  "AGENTS.md"
  "docs/agents/issue-tracker.md"
  "docs/agents/triage-labels.md"
  "docs/agents/domain.md"
  "licenses/mattpocock-skills-MIT.txt"
  "licenses/humanlayer-skills-LICENSE.txt"
  "licenses/pstack-MIT.txt"
)

expected_skill_metadata=(
  "skills/i-learn/agents/openai.yaml"
  "skills/teams/agents/openai.yaml"
  "skills/set-goal/agents/openai.yaml"
)

expected_explicit_only_metadata=(
  "skills/i-learn/agents/openai.yaml"
  "skills/teams/agents/openai.yaml"
)

removed_skills=(
  "skills/wait-what"
  "skills/codex"
  "skills/reuse-opportunity-review"
  "skills/review-animations"
  "skills/codebase-advisor"
  "skills/consultation-brief"
  "skills/redesign-existing-projects"
  "skills/agent-groupchat"
  "plugins/orchestrated-delivery/skills/codex-thread-manager"
  "skills/musk-5-step"
  "skills/clarify-and-reuse"
  "skills/delivery-loop"
  "skills/idea2implement"
  "skills/improve"
  "skills/to-issues"
  "skills/to-prd"
  "skills/verification-before-completion"
  "skills/write-handoff"
)

expected_archived=(
  "archive/retired-2027-01-01/skills/wait-what/SKILL.md"
  "archive/retired-2026-11-12/skills/reuse-opportunity-review/SKILL.md"
  "archive/retired-2026-11-12/skills/review-animations/SKILL.md"
  "archive/retired-2026-11-12/skills/codebase-advisor/SKILL.md"
  "archive/retired-2026-11-12/skills/consultation-brief/SKILL.md"
  "archive/retired-2026-11-12/skills/redesign-existing-projects/SKILL.md"
  "archive/retired-2026-10-24/skills/agent-groupchat/SKILL.md"
  "archive/retired-2026-10-24/skills/agent-groupchat/agents/openai.yaml"
  "archive/retired-2026-10-24/skills/agent-groupchat/scripts/groupchat.sh"
  "archive/retired-2026-10-24/tests/test-groupchat.sh"
  "archive/retired-2026-09-04/skills/musk-5-step/SKILL.md"
  "archive/retired-2026-08-25/skills/clarify-and-reuse/SKILL.md"
  "archive/retired-2026-08-25/skills/delivery-loop/SKILL.md"
  "archive/retired-2026-08-25/skills/idea2implement/SKILL.md"
  "archive/retired-2026-08-25/skills/improve/SKILL.md"
  "archive/retired-2026-08-25/skills/verification-before-completion/SKILL.md"
  "archive/retired-2026-08-25/skills/write-handoff/SKILL.md"
  "archive/retired-2026-08-25/docs/evals/idea2implement.md"
  "archive/retired-2026-08-25/plugins/orchestrated-delivery/skills/delivery-loop/SKILL.md"
  "archive/retired-2026-10-24/plugins/orchestrated-delivery/.codex-plugin/plugin.json"
  "archive/retired-2026-10-24/plugins/orchestrated-delivery/skills/codex-thread-manager/SKILL.md"
  "archive/retired-2026-10-24/plugins/orchestrated-delivery/skills/codex-thread-manager/agents/openai.yaml"
  "archive/retired-2026-11-20/agents/architect.toml"
  "archive/retired-2026-11-20/agents/bug-reproducer.toml"
  "archive/retired-2026-11-20/agents/docs-maintainer.toml"
  "archive/retired-2026-11-20/agents/docs-researcher.toml"
  "archive/retired-2026-11-20/agents/product-designer.toml"
  "archive/retired-2026-11-20/agents/security-auditor.toml"
)

expected_agents=(
  "agents/code-reviewer.toml"
)

missing=0

for skill in "${expected_skills[@]}"; do
  skill_file="$HARNESS_DIR/$skill/SKILL.md"
  if [ ! -f "$skill_file" ]; then
    printf 'missing skill: %s\n' "$skill" >&2
    missing=1
    continue
  fi

  skill_name="${skill#skills/}"
  declared_name="$(sed -n 's/^name:[[:space:]]*//p' "$skill_file" | head -n 1)"
  declared_name="${declared_name#\"}"
  declared_name="${declared_name%\"}"
  declared_name="${declared_name#\'}"
  declared_name="${declared_name%\'}"
  if [ "$declared_name" != "$skill_name" ]; then
    printf 'skill name mismatch: %s declares %s\n' "$skill" "$declared_name" >&2
    missing=1
  fi
done

for agent in "${expected_agents[@]}"; do
  if [ ! -f "$HARNESS_DIR/$agent" ]; then
    printf 'missing agent: %s\n' "$agent" >&2
    missing=1
  fi
done

for doc in "${expected_docs[@]}"; do
  if [ ! -f "$HARNESS_DIR/$doc" ]; then
    printf 'missing documentation: %s\n' "$doc" >&2
    missing=1
  fi
done

for metadata in "${expected_skill_metadata[@]}"; do
  if [ ! -f "$HARNESS_DIR/$metadata" ]; then
    printf 'missing skill metadata: %s\n' "$metadata" >&2
    missing=1
  fi
done

for archived in "${expected_archived[@]}"; do
  if [ ! -f "$HARNESS_DIR/$archived" ]; then
    printf 'missing archived artifact: %s\n' "$archived" >&2
    missing=1
  fi
done

for metadata in "${expected_explicit_only_metadata[@]}"; do
  if ! grep -Eq '^[[:space:]]+allow_implicit_invocation:[[:space:]]+false[[:space:]]*$' "$HARNESS_DIR/$metadata"; then
    printf 'skill metadata is not explicit-only: %s\n' "$metadata" >&2
    missing=1
  fi
done

while IFS=$'\t' read -r skill _; do
  [ "$skill" = "skill" ] && continue
  if [ ! -f "$HARNESS_DIR/skills/$skill/SKILL.md" ]; then
    printf 'upstream-skills.tsv lists a skill missing from skills/: %s\n' "$skill" >&2
    missing=1
  fi
done < "$HARNESS_DIR/upstream-skills.tsv"

# taste-skill photographs are git-ignored and restored by sync-upstream-skills.sh.
if ! ls "$HARNESS_DIR"/skills/design-taste-frontend/assets/photos/img/*.webp > /dev/null 2>&1; then
  printf 'design-taste-frontend photographs are missing; run scripts/sync-upstream-skills.sh\n' >&2
  missing=1
fi

for skill in "${removed_skills[@]}"; do
  if [ -f "$HARNESS_DIR/$skill/SKILL.md" ]; then
    printf 'retired or renamed skill is still active: %s\n' "$skill" >&2
    missing=1
  fi
done

for legacy_name in "to-issues" "to-prd"; do
  if grep -R -Fq "$legacy_name" "$HARNESS_DIR/skills"; then
    printf 'stale operational skill reference: %s\n' "$legacy_name" >&2
    missing=1
  fi
done

if [ "$missing" -ne 0 ]; then
  exit 1
fi

printf 'harness ok: %s skills, %s archived artifacts, %s agents\n' "${#expected_skills[@]}" "${#expected_archived[@]}" "${#expected_agents[@]}"
