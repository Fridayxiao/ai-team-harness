#!/usr/bin/env bash
set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

expected_skills=(
  "skills/agent-groupchat"
  "skills/animation-vocabulary"
  "skills/codebase-advisor"
  "skills/code-review"
  "skills/codex"
  "skills/codebase-design"
  "skills/consultation-brief"
  "skills/design-taste-frontend"
  "skills/diagnosing-bugs"
  "skills/domain-modeling"
  "skills/emil-design-eng"
  "skills/grill-with-docs"
  "skills/grilling"
  "skills/handoff"
  "skills/implement"
  "skills/improve-codebase-architecture"
  "skills/prototype"
  "skills/pr-readiness"
  "skills/receiving-code-review"
  "skills/redesign-existing-projects"
  "skills/research"
  "skills/reuse-opportunity-review"
  "skills/review-animations"
  "skills/set-goal"
  "skills/show-me"
  "skills/setup-matt-pocock-skills"
  "skills/tdd"
  "skills/teach"
  "skills/wait-what"
  "skills/writing-for-agents"
  "skills/to-spec"
  "skills/to-tickets"
  "skills/to-questionnaire"
  "skills/wayfinder"
  "skills/web-design-guidelines"
)

expected_docs=(
  "README.md"
  "docs/manifest.md"
  "licenses/mattpocock-skills-MIT.txt"
  "licenses/humanlayer-skills-LICENSE.txt"
)

expected_skill_metadata=(
  "skills/agent-groupchat/agents/openai.yaml"
  "skills/codebase-advisor/agents/openai.yaml"
  "skills/code-review/agents/openai.yaml"
  "skills/codex/agents/openai.yaml"
  "skills/codebase-design/agents/openai.yaml"
  "skills/diagnosing-bugs/agents/openai.yaml"
  "skills/domain-modeling/agents/openai.yaml"
  "skills/grill-with-docs/agents/openai.yaml"
  "skills/grilling/agents/openai.yaml"
  "skills/handoff/agents/openai.yaml"
  "skills/implement/agents/openai.yaml"
  "skills/improve-codebase-architecture/agents/openai.yaml"
  "skills/prototype/agents/openai.yaml"
  "skills/receiving-code-review/agents/openai.yaml"
  "skills/research/agents/openai.yaml"
  "skills/reuse-opportunity-review/agents/openai.yaml"
  "skills/review-animations/agents/openai.yaml"
  "skills/set-goal/agents/openai.yaml"
  "skills/setup-matt-pocock-skills/agents/openai.yaml"
  "skills/tdd/agents/openai.yaml"
  "skills/teach/agents/openai.yaml"
  "skills/wait-what/agents/openai.yaml"
  "skills/writing-for-agents/agents/openai.yaml"
  "skills/to-spec/agents/openai.yaml"
  "skills/to-tickets/agents/openai.yaml"
  "skills/to-questionnaire/agents/openai.yaml"
  "skills/wayfinder/agents/openai.yaml"
)

expected_explicit_only_metadata=(
  "skills/to-questionnaire/agents/openai.yaml"
  "skills/teach/agents/openai.yaml"
  "skills/wait-what/agents/openai.yaml"
  "skills/codebase-advisor/agents/openai.yaml"
  "skills/codex/agents/openai.yaml"
  "skills/grill-with-docs/agents/openai.yaml"
  "skills/handoff/agents/openai.yaml"
  "skills/implement/agents/openai.yaml"
  "skills/improve-codebase-architecture/agents/openai.yaml"
  "skills/review-animations/agents/openai.yaml"
  "skills/to-spec/agents/openai.yaml"
  "skills/to-tickets/agents/openai.yaml"
  "skills/setup-matt-pocock-skills/agents/openai.yaml"
  "skills/wayfinder/agents/openai.yaml"
)

removed_skills=(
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
  "archive/retired-2026-09-04/skills/musk-5-step/SKILL.md"
  "archive/retired-2026-08-25/skills/clarify-and-reuse/SKILL.md"
  "archive/retired-2026-08-25/skills/delivery-loop/SKILL.md"
  "archive/retired-2026-08-25/skills/idea2implement/SKILL.md"
  "archive/retired-2026-08-25/skills/improve/SKILL.md"
  "archive/retired-2026-08-25/skills/verification-before-completion/SKILL.md"
  "archive/retired-2026-08-25/skills/write-handoff/SKILL.md"
  "archive/retired-2026-08-25/docs/evals/idea2implement.md"
  "archive/retired-2026-08-25/plugins/orchestrated-delivery/skills/delivery-loop/SKILL.md"
)

expected_plugins=(
  "plugins/orchestrated-delivery/.codex-plugin/plugin.json"
  "plugins/orchestrated-delivery/skills/codex-thread-manager/SKILL.md"
  "plugins/orchestrated-delivery/skills/codex-thread-manager/agents/openai.yaml"
)

expected_agents=(
  "agents/architect.toml"
  "agents/bug-reproducer.toml"
  "agents/code-reviewer.toml"
  "agents/docs-maintainer.toml"
  "agents/docs-researcher.toml"
  "agents/product-designer.toml"
  "agents/security-auditor.toml"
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

for plugin_file in "${expected_plugins[@]}"; do
  if [ ! -f "$HARNESS_DIR/$plugin_file" ]; then
    printf 'missing plugin file: %s\n' "$plugin_file" >&2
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

printf 'harness ok: %s skills, %s plugin files, %s agents\n' "${#expected_skills[@]}" "${#expected_plugins[@]}" "${#expected_agents[@]}"
