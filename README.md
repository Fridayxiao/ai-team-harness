# AI Team Harness

Portable harness for sharing David's custom skills, selected upstream skills, Codex plugins, and one Codex sub-agent team across machines and projects.

The engineering workflow and selected productivity skills come from [Matt Pocock's skills repository](https://github.com/mattpocock/skills). Credit for those skills belongs to Matt and the upstream contributors. This harness includes a selected subset alongside local skills; see the catalog below and [source manifest](docs/manifest.md) for provenance and compatibility changes.

## Contents

- `skills/`: portable skill copies in a flat namespace.
- `archive/`: retired local skills and their supporting artifacts; excluded from installation.
- `agents/`: the 7 Codex sub-agent TOML files.
- `plugins/`: portable Codex plugins that bundle related skills and metadata.
- `docs/manifest.md`: exact source lineage, upstream snapshot, and adaptation notes.
- `licenses/`: third-party license notices for adapted skill sources.
- `scripts/install-global-skills.sh`: copy skills into a user-level skills directory.
- `scripts/verify-harness.sh`: check that the expected skills, plugins, and agents exist.

## Skill Catalog

### Local and retained skills

- `agent-groupchat`
- `animation-vocabulary`
- `codebase-advisor`
- `codex` — for Claude Code: delegates implementation, reviews, diagnosis, and research to the Codex CLI with a structured brief and a checkable definition of done; explicit-only for Codex itself.
- `consultation-brief` — prepares self-contained questions and evidence for another model or expert; does not send materials or invoke models.
- `design-taste-frontend`
- `emil-design-eng`
- `pr-readiness` — reviews and refines a candidate PR for unnecessary code, misleading tests, awkward APIs, realistic usage, and coherent commits.
- `receiving-code-review`
- `redesign-existing-projects`
- `reuse-opportunity-review`
- `review-animations`
- `set-goal`
- `show-me` — concise visual explanations using diagrams, trees, diffs, or focused HTML; copied from HumanLayer.
- `web-design-guidelines`

### Matt Pocock upstream skills

The following skills are copied from [`mattpocock/skills`](https://github.com/mattpocock/skills) `main` at commit [`3cca18b368ae95cdbdebbff572ccafa662551015`](https://github.com/mattpocock/skills/commit/3cca18b368ae95cdbdebbff572ccafa662551015):

- `code-review`
- `codebase-design`
- `diagnosing-bugs`
- `domain-modeling`
- `grill-with-docs`
- `grilling`
- `handoff`
- `implement`
- `improve-codebase-architecture`
- `prototype`
- `research`
- `setup-matt-pocock-skills`
- `tdd`
- `teach`
- `to-spec`
- `to-tickets`
- `to-questionnaire`
- `wayfinder`
- `wait-what`
- `writing-for-agents`

These directories preserve the upstream skill body, supporting resources, `agents/openai.yaml`, and invocation policies without local semantic rewrites. For Codex validation, Claude-only `disable-model-invocation` and `argument-hint` frontmatter keys are removed; explicit-only behavior remains defined by the upstream `agents/openai.yaml`. No other upstream content is changed.

See [docs/manifest.md](docs/manifest.md) for per-skill provenance and [the MIT notice](licenses/mattpocock-skills-MIT.txt) for licensing.

### Archived workflow skills

The local workflow skills `delivery-loop`, `idea2implement`, `improve`, `write-handoff`, `clarify-and-reuse`, and `verification-before-completion` were retired on 2026-08-25 because their responsibilities overlap Matt's composable engineering flow or repository-level instructions. They remain under `archive/retired-2026-08-25/` for reference and are not installed. The distinct broad-audit capability from `improve` was restored under the explicit-only, non-conflicting name `codebase-advisor`.

`musk-5-step` was archived under `archive/retired-2026-09-04/` because its mandatory workflow overlaps requirement questioning and simplification already covered by Matt's skills and repository instructions.

Cloudflare-published skills that may exist under `~/.codex/skills` are intentionally excluded.

## Plugins

- `orchestrated-delivery`: retained plugin identity containing only `$codex-thread-manager`; the former `$delivery-loop` bundle is archived.

## Agent Team

The `agents/` directory contains:

- `architect`
- `bug-reproducer`
- `code-reviewer`
- `docs-maintainer`
- `docs-researcher`
- `product-designer`
- `security-auditor`

## Install

From this directory:

```bash
./scripts/verify-harness.sh
./scripts/install-global-skills.sh
```

For the group chat's claim and message behavior, run `bash tests/test-groupchat.sh`. It uses disposable local boards, not installed skills or a remote repository.

By default, the install script copies every skill to:

```text
~/.agents/skills
```

Override the target when needed:

```bash
SKILLS_HOME="$HOME/.codex/skills" ./scripts/install-global-skills.sh
```

The installer copies files rather than creating symlinks, so installed skills keep working if the harness moves. It archives known retired skills outside the discovery root under `~/.agents/skills-archive/`, replaces an existing active target skill with the current harness copy, and skips directories without a `SKILL.md`. Override that sibling archive location with `SKILLS_ARCHIVE_HOME` when needed.

Plugins remain source bundles under `plugins/`; install or refresh them through Codex plugin tooling from the cloned path.

To require the PR refinement pass, add this instruction to your global or project `AGENTS.md` (the installer does not edit it):

> Before preparing or opening a PR, use the `pr-readiness` skill to review and refine the changes.

The `codex` skill keeps Codex briefs and logs in `.codex-runs/` at each repo root. Ignore that folder in every repository through your global git ignore file (the default location is `~/.config/git/ignore`):

```bash
mkdir -p ~/.config/git && echo '.codex-runs/' >> ~/.config/git/ignore
```

To have Claude Code use Codex in place of fresh subagents, add this to your global `CLAUDE.md` (the installer does not edit it):

> Use Codex through the `codex` skill wherever you would spawn a fresh subagent, including subagents that another skill's steps call for. Keep the Agent tool for forks that need this conversation's context and for claude-code-guide questions about Claude Code itself.
