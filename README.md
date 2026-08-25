# AI Team Harness

Portable harness for sharing David's custom skills, selected upstream skills, Codex plugins, and one Codex sub-agent team across machines and projects.

## Contents

- `skills/`: portable skill copies in a flat namespace.
- `archive/`: retired local skills and their supporting artifacts; excluded from installation.
- `agents/`: the 8 Codex sub-agent TOML files.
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
- `design-taste-frontend`
- `emil-design-eng`
- `musk-5-step`
- `receiving-code-review`
- `redesign-existing-projects`
- `reuse-opportunity-review`
- `review-animations`
- `set-goal`
- `web-design-guidelines`

### Matt Pocock upstream skills

The following skills are copied from [`mattpocock/skills`](https://github.com/mattpocock/skills) `main` at commit [`6654f6b60cd9d5be8b54c6fafe44346dabeb3b76`](https://github.com/mattpocock/skills/commit/6654f6b60cd9d5be8b54c6fafe44346dabeb3b76):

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
- `to-spec`
- `to-tickets`
- `wayfinder`

These directories preserve the upstream skill body, supporting resources, `agents/openai.yaml`, and invocation policies without local semantic rewrites. For Codex validation, Claude-only `disable-model-invocation` and `argument-hint` frontmatter keys are removed; explicit-only behavior remains defined by the upstream `agents/openai.yaml`. No other upstream content is changed.

See [docs/manifest.md](docs/manifest.md) for per-skill provenance and [the MIT notice](licenses/mattpocock-skills-MIT.txt) for licensing.

### Archived workflow skills

The local workflow skills `delivery-loop`, `idea2implement`, `improve`, `write-handoff`, `clarify-and-reuse`, and `verification-before-completion` were retired on 2026-08-25 because their responsibilities overlap Matt's composable engineering flow or repository-level instructions. They remain under `archive/retired-2026-08-25/` for reference and are not installed. The distinct broad-audit capability from `improve` was restored under the explicit-only, non-conflicting name `codebase-advisor`.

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
- `test-engineer`

## Install

From this directory:

```bash
./scripts/verify-harness.sh
./scripts/install-global-skills.sh
```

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
