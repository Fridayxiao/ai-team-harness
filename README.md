# AI Team Harness

Portable harness for sharing David's custom skills, selected upstream skills, and one Codex sub-agent across machines and projects.

The engineering workflow and selected productivity skills come from [Matt Pocock's skills repository](https://github.com/mattpocock/skills). Credit for those skills belongs to Matt and the upstream contributors. This harness includes a selected subset alongside local skills; see the catalog below for each skill's source and the [source manifest](docs/manifest.md) for lineage.

## Contents

- `skills/`: portable skill copies in a flat namespace.
- `archive/`: retired local skills, plugins, and their supporting artifacts; excluded from installation.
- `agents/`: the Codex `code-reviewer` sub-agent TOML file.
- `instructions/`: copies of the global `CLAUDE.md` and `AGENTS.md` instruction files.
- `AGENTS.md` and `docs/agents/`: instructions for agents working on this repository; see Project Issue Tracker.
- `.scratch/`: this repository's issues, as local markdown files.
- `upstream-skills.tsv`: source repository, path, and current commit for every upstream skill.
- `docs/manifest.md`: source lineage and history.
- `licenses/`: third-party license notices for adapted skill sources.
- `scripts/install-global-skills.sh`: copy skills into a user-level skills directory.
- `scripts/sync-upstream-skills.sh`: update upstream skills to their repositories' latest commit.
- `scripts/verify-harness.sh`: check that the expected skills, archived artifacts, and agents exist.

## Skill Catalog

Every active skill and where it comes from. "Local" skills are maintained in this harness. Upstream skills are verbatim copies that follow their source repository: `upstream-skills.tsv` records each skill's repository, path, and the commit it currently matches. Per-skill lineage and history live in [docs/manifest.md](docs/manifest.md).

| Skill | Source | Notes |
|---|---|---|
| `animation-vocabulary` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/animation-vocabulary` |  |
| `benchmark-checklist` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/benchmark-checklist` |  |
| `blast-radius` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/blast-radius` | Explicit-only. Where it says `arena`, use `teams`. |
| `choreograph` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/choreograph` |  |
| `code-review` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/code-review` |  |
| `codebase-design` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/codebase-design` |  |
| `correct` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/correct` | Explicit-only. |
| `create-verification-skill` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/create-verification-skill` | Explicit-only. Generates a `verify-<app>` skill inside a product repository. |
| `design-taste-frontend` | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) `skills/taste-skill` |  |
| `diagnosing-bugs` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/diagnosing-bugs` |  |
| `domain-modeling` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/domain-modeling` |  |
| `emil-design-eng` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/emil-design-eng` |  |
| `engineering` | Local | [Engineering rules](skills/engineering/SKILL.md) for design, implementation, data, security, recovery, testing and local Git commits. |
| `gestures` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/gestures` |  |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/grill-with-docs` |  |
| `grilling` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/productivity/grilling` |  |
| `handoff` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/productivity/handoff` |  |
| `how` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/how` |  |
| `i-learn` | Local | Explicit-only learning mode for AI-assisted projects: prioritizes understanding architecture tradeoffs, internals, and debugging over shipping speed, with a cross-project archive under `~/.i-learn/`. |
| `implement` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/implement` |  |
| `implement-spec` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/implement-spec` |  |
| `improve-animations` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/improve-animations` |  |
| `improve-codebase-architecture` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/improve-codebase-architecture` |  |
| `pick-ui-library` | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/pick-ui-library` |  |
| `pr` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/pr` |  |
| `pr-readiness` | Local | Pre-PR review and cleanup. |
| `prototype` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/prototype` |  |
| `receiving-code-review` | [obra/superpowers](https://github.com/obra/superpowers) `skills/receiving-code-review` |  |
| `reframe` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/reframe` |  |
| `research` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/research` |  |
| `retro` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/retro` |  |
| `set-goal` | Local | Codex goal definition. |
| `setup-matt-pocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/setup-matt-pocock-skills` |  |
| `sharpen` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/sharpen` |  |
| `show-me` | [humanlayer/skills](https://github.com/humanlayer/skills) `plugins/show-me/skills/show-me` |  |
| `statechart` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/statechart` | Explicit-only. 4.5 MB, 499 files. Checking a model needs `mise`, or an existing Java 11+ (`JAVA`) and `tla2tools.jar` (`TLA2TOOLS`). |
| `sync-up` | Local | [Checks in](skills/sync-up/SKILL.md) on request, at agreed milestones or commit counts, and when the user may want to steer the work. Carries important changes and open questions across updates. Independent, reversible work continues by default. |
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/tdd` |  |
| `teach` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/productivity/teach` |  |
| `teams` | Local | The lead agent (Claude or Gemini) delegates work to Codex, Claude, or Gemini through T3 Code's `delegate_task`, or to the Codex CLI outside T3 Code; explicit-only for Codex. |
| `to-questionnaire` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/productivity/to-questionnaire` |  |
| `to-spec` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/to-spec` |  |
| `to-tickets` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/to-tickets` |  |
| `triage` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/triage` |  |
| `typescript-best-practices` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/typescript-best-practices` | Explicit-only, but `engineering` tells agents to read it before writing TypeScript. |
| `unslop` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/unslop` |  |
| `wayfinder` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/engineering/wayfinder` |  |
| `web-design-guidelines` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) `skills/web-design-guidelines` |  |
| `why` | [backnotprop/pstack](https://github.com/backnotprop/pstack) `skills/why` |  |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) `skills/productivity/writing-for-agents` |  |

Licenses: [Matt Pocock (MIT)](licenses/mattpocock-skills-MIT.txt), [HumanLayer](licenses/humanlayer-skills-LICENSE.txt), [pstack (MIT)](licenses/pstack-MIT.txt).

### Updating upstream skills

```bash
./scripts/sync-upstream-skills.sh   # replace upstream skills with each repo's default-branch copy
git diff                            # review what upstream changed
./scripts/verify-harness.sh
./scripts/install-global-skills.sh
```

The sync script fetches every repository before changing anything, so a network failure leaves the harness untouched. It prints each skill it updated and rewrites the commits in `upstream-skills.tsv`. If upstream deleted or moved a skill, the script leaves that skill in place, reports it, and exits 1; archive it or fix its path in `upstream-skills.tsv` by hand. Upstream frontmatter and `agents/openai.yaml` are never edited locally, so invocation policy is whatever upstream ships.

The photographs bundled with `design-taste-frontend` (jpg, jpeg, webp; about 79 MB) are git-ignored. After cloning the harness, run `./scripts/sync-upstream-skills.sh` before installing; `verify-harness.sh` fails until the photographs are present. The sync fetches each repository's latest commit, so on a fresh clone the skills may move past the commits recorded in `upstream-skills.tsv`; review `git diff` as usual.

### Archived workflow skills

`wait-what` was retired at the user's request on 2027-01-01 and archived under `archive/retired-2027-01-01/`. Asking for a clearer explanation in plain words does the same job.

The local workflow skills `delivery-loop`, `idea2implement`, `improve`, `write-handoff`, `clarify-and-reuse`, and `verification-before-completion` were retired on 2026-08-25 because their responsibilities overlap Matt's composable engineering flow or repository-level instructions. They remain under `archive/retired-2026-08-25/` for reference and are not installed.

`musk-5-step` was archived under `archive/retired-2026-09-04/` because its mandatory workflow overlaps requirement questioning and simplification already covered by Matt's skills and repository instructions.

`codebase-advisor`, `consultation-brief`, `reuse-opportunity-review`, and `review-animations` were retired at the user's request on 2026-11-12 and archived under `archive/retired-2026-11-12/`. `reuse-opportunity-review` overlapped Matt's `retro`; `review-animations` overlapped `emil-design-eng`, which comes from the same author and includes a review format.

`redesign-existing-projects` was archived under `archive/retired-2026-11-12/` because upstream (`Leonxlnx/taste-skill`) merged it into `design-taste-frontend` and deleted it on 2026-10-19.

`agent-groupchat` was retired at the user's request on 2026-10-24. Its complete source and dedicated test are preserved under `archive/retired-2026-10-24/` and excluded from installation. The archived test can be run with `bash archive/retired-2026-10-24/tests/test-groupchat.sh`.

Cloudflare-published skills that may exist under `~/.codex/skills` are intentionally excluded.

## Archived Plugins

`orchestrated-delivery`, containing `codex-thread-manager`, was retired on 2026-10-24. Current Codex tool instructions and the `agents-manager` project rules cover its requirements; the plugin has no unique tools or scripts. Its complete source remains under `archive/retired-2026-10-24/plugins/orchestrated-delivery/` and is excluded from installation.

## Codex Agent

`agents/code-reviewer.toml` is the one Codex sub-agent definition in use. It is a copy of `~/.codex/agents/code-reviewer.toml` and the installer does not copy it; to install it on another machine, copy it to `~/.codex/agents/`.

The other six definitions (`architect`, `bug-reproducer`, `docs-maintainer`, `docs-researcher`, `product-designer`, `security-auditor`) were outdated and unused. They were archived at the user's request on 2026-11-20 under `archive/retired-2026-11-20/agents/`.

## Global Instructions

`instructions/CLAUDE.md` and `instructions/AGENTS.md` are copies of the user-level instruction files `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`, saved on 2026-11-21. The installer does not copy them. Edit the installed files first, then copy them back here; to set up another machine, copy them to those paths.

The two files share most rules. They differ in two places only. `CLAUDE.md` has the Subagents section and sends second opinions and code reviews to Codex, because the lead agents read it: Claude Code, and Antigravity through the user's own configuration. Codex does not lead, so `AGENTS.md` has no Subagents section.

## Project Issue Tracker

Work on this harness is tracked with Matt Pocock's engineering skills, set up on 2026-11-21 with `setup-matt-pocock-skills`. Issues are local markdown files under `.scratch/`, committed with the repository, so they are public: keep secrets and private details out of them. `docs/agents/` holds the tracker conventions, the triage roles, and the domain-doc rules.

The root `AGENTS.md` holds these project rules. It is separate from `instructions/AGENTS.md`, which is a copy of the user-level Codex instructions. Claude Code v2.1.277 and later reads the root `AGENTS.md` directly because the repository has no `CLAUDE.md`; adding a `CLAUDE.md` here would stop that, so import `AGENTS.md` from it if one is ever needed.

## Install

From this directory (on a fresh clone, run `./scripts/sync-upstream-skills.sh` first to restore the git-ignored photographs):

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

To require the PR refinement pass, add this instruction to your global or project `AGENTS.md` (the installer does not edit it):

> Before preparing or opening a PR, use the `pr-readiness` skill to review and refine the changes.

Outside T3 Code, the `teams` skill keeps Codex briefs and logs in `.codex-runs/` at each repo root. Ignore that folder in every repository through your global git ignore file (the default location is `~/.config/git/ignore`):

```bash
mkdir -p ~/.config/git && echo '.codex-runs/' >> ~/.config/git/ignore
```

To have the lead agent use the `teams` skill in place of fresh subagents, add this to your global `CLAUDE.md` (the installer does not edit it):

> Use the `teams` skill wherever you would spawn a fresh subagent, including subagents another skill calls for. Keep your own subagent tool for subagents that need this conversation's context, such as forks, and for helper agents built into your own tool.
