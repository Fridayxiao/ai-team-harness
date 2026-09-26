# Harness Manifest

Date captured: 2026-09-04

## Local Source Snapshots

These harness copies originate from local user-level sources or retained local bundles.

| Skill | Source Path |
|---|---|
| `agent-groupchat` | Authored in this harness on 2026-08-14. Simplified on 2026-09-05 to messages, advisory file claims, and optional rendered snapshots. Removed Git operations, code-state tracking, cursors, and polling; new completions reference an exact claim and match its owner. Historical task-only completions remain readable with owner/order scoping. |
| `animation-vocabulary` | `/Users/david/.agents/skills/animation-vocabulary` |
| `consultation-brief` | Authored locally on 2026-09-04, translated into English and copied into this harness. Installed at `/Users/david/.agents/skills/consultation-brief`; the identical `.codex/skills` copy was removed to avoid duplication. Prepares consultation materials only; output follows the user's language. |
| `codex` | Authored on 2026-09-24 for Claude Code; installed at `/Users/david/.agents/skills/codex`. Claude Code delegates implementation, reviews, diagnosis, and research to the Codex CLI through `codex exec`, and uses it in place of fresh subagents. Long runs use Claude Code background tasks, which have no timeout (verified on 2026-09-25 with a 131-second Codex run under a 60-second timeout); an earlier detached runner script was removed because it duplicated that and kept Codex running after Claude Code exited. `brief-template.md` requires every brief to carry a checkable definition of done; `codex-instructions.md` is passed as Codex `developer_instructions` so Codex knows Claude Code, not the user, sends its prompts. `agents/openai.yaml` makes it explicit-only for Codex, which should not invoke it on itself. Flag behaviour verified against codex-cli 0.156.1. |
| `codebase-advisor` | Derived from the archived `improve`; renamed, made explicit-only, and bounded away from Matt's architecture-only `improve-codebase-architecture`. |
| `design-taste-frontend` | `/Users/david/.agents/skills/design-taste-frontend` |
| `emil-design-eng` | `/Users/david/.agents/skills/emil-design-eng` |
| `pr-readiness` | Authored for this harness on 2026-09-04; installed at `/Users/david/.agents/skills/pr-readiness`. The identical `.codex/skills` copy was removed to avoid duplication. Performs scoped pre-PR review and cleanup; complements the upstream `code-review` reporting workflow without depending on it. The global trigger is documented in README. |
| `redesign-existing-projects` | `/Users/david/.agents/skills/redesign-existing-projects` |
| `reuse-opportunity-review` | `/Users/david/.agents/skills/reuse-opportunity-review` |
| `review-animations` | `/Users/david/.agents/skills/review-animations` |
| `set-goal` | Local skill strengthened on 2026-08-25 with core-focus review and a stagnation gate for long-running goals; installed to `/Users/david/.agents/skills/set-goal`. |
| `web-design-guidelines` | `/Users/david/.agents/skills/web-design-guidelines` |

On 2026-09-09, `consultation-brief` adopted recipient framing and focused questions inspired by Matt's `to-questionnaire`. It retains evidence, attempted fixes, counterevidence, and uncertainty for expert judgment. `to-questionnaire` remains the separate workflow for collecting missing information through a fill-in document.

## Matt Pocock Upstream Skills

Upstream repository: [`mattpocock/skills`](https://github.com/mattpocock/skills)

- Branch: `main`
- Commit: [`3cca18b368ae95cdbdebbff572ccafa662551015`](https://github.com/mattpocock/skills/commit/3cca18b368ae95cdbdebbff572ccafa662551015)
- Rechecked on 2026-09-04: upstream changes since the previous snapshot affect only its developer linking script and `CLAUDE.md`; selected skill contents are unchanged.
- License: MIT; retained at `licenses/mattpocock-skills-MIT.txt`

| Harness Skill | Upstream Path | Sync Status |
|---|---|---|
| `code-review` | `skills/engineering/code-review` | Exact upstream copy. |
| `codebase-design` | `skills/engineering/codebase-design` | Exact upstream copy. |
| `diagnosing-bugs` | `skills/engineering/diagnosing-bugs` | Exact upstream copy. |
| `domain-modeling` | `skills/engineering/domain-modeling` | Exact upstream copy. |
| `grill-with-docs` | `skills/engineering/grill-with-docs` | Upstream copy with Claude-only frontmatter removed; upstream Codex invocation policy retained. |
| `grilling` | `skills/productivity/grilling` | Exact upstream copy. |
| `handoff` | `skills/productivity/handoff` | Upstream copy with Claude-only frontmatter removed; replaces the active local `write-handoff`. |
| `implement` | `skills/engineering/implement` | Upstream copy with Claude-only frontmatter removed; replaces the active local `delivery-loop`. |
| `improve-codebase-architecture` | `skills/engineering/improve-codebase-architecture` | Upstream copy with Claude-only frontmatter removed. |
| `prototype` | `skills/engineering/prototype` | Exact upstream copy. |
| `research` | `skills/engineering/research` | Exact upstream copy; required by the `wayfinder` research ticket flow. |
| `setup-matt-pocock-skills` | `skills/engineering/setup-matt-pocock-skills` | Upstream copy with Claude-only frontmatter removed, including GitHub, GitLab, and local wayfinding operations. |
| `tdd` | `skills/engineering/tdd` | Exact upstream copy. |
| `teach` | `skills/productivity/teach` | Added 2026-09-09; upstream copy with Claude-only frontmatter removed, supporting formats and explicit-only Codex metadata retained. |
| `to-spec` | `skills/engineering/to-spec` | Upstream copy with Claude-only frontmatter removed. |
| `to-tickets` | `skills/engineering/to-tickets` | Upstream copy with Claude-only frontmatter removed. |
| `to-questionnaire` | `skills/productivity/to-questionnaire` | Added 2026-09-09; upstream copy with Claude-only frontmatter removed and explicit-only Codex metadata retained. |
| `wayfinder` | `skills/engineering/wayfinder` | Upstream copy with Claude-only frontmatter removed. |
| `wait-what` | `skills/productivity/wait-what` | Added 2026-09-09; upstream copy with Claude-only frontmatter removed and explicit-only Codex metadata retained. |
| `writing-for-agents` | `skills/productivity/writing-for-agents` | Added 2026-09-09; exact upstream copy with supporting mechanics reference and model-invoked metadata. |

### Upstream Selection Policy

- Matt's upstream wording, supporting resources, and invocation metadata take precedence over conflicting local workflow behavior.
- Selected upstream directories are copied verbatim except that Codex rejects Claude-only `disable-model-invocation` and `argument-hint` frontmatter. Those keys are removed while upstream `agents/openai.yaml` preserves the invocation policy; local integration is otherwise recorded in harness docs rather than embedded into the skills.
- `in-progress`, `deprecated`, `misc`, and `personal` upstream buckets are not mirrored automatically.
- Stable upstream skills outside the selected engineering flow are added only when explicitly requested or required by an installed skill.

### Rename Migration

The v1.1.0 planning rename was applied atomically:

- `to-prd` → `to-spec`
- `to-issues` → `to-tickets`

No aliases are retained. Keeping both names would duplicate trigger surfaces and let old planning behavior continue drifting.

## Archived Workflow Skills

`musk-5-step` is preserved under `archive/retired-2026-09-04/skills/`. Its mandatory five-stage workflow and fixed outputs add process overhead; requirement questioning and simplification are covered by Matt's skills and repository instructions.

The following former active skills and supporting artifacts are preserved under `archive/retired-2026-08-25/` and excluded from installation:

| Archived Item | Reason |
|---|---|
| `skills/delivery-loop` | Its end-to-end orchestration conflicts with Matt's composable `implement` flow. |
| `skills/idea2implement` | Its idea-to-delivery orchestration overlaps `grill-with-docs`, `wayfinder`, `to-spec`, and `to-tickets`. |
| `skills/improve` | Original target-only advisor skill retained under its old name; its distinct broad-audit behavior was restored as explicit-only `codebase-advisor`, while architecture-only surveys remain owned by Matt's `improve-codebase-architecture`. |
| `skills/write-handoff` | Replaced by Matt's `handoff`. |
| `skills/clarify-and-reuse` | Its broad automatic workflow overlaps Matt's explicit grilling and model-invoked research/design skills; its reuse-first behavior was intentionally not retained. |
| `skills/verification-before-completion` | Its verification gate duplicates Matt's `implement`/`code-review` flow and the repository's AGENTS instructions. |
| `docs/evals/idea2implement*` | Evaluation material retained with the archived skill. |
| `plugins/orchestrated-delivery/skills/delivery-loop` | Retired plugin copy; the active plugin retains only `codex-thread-manager`. |

## Other Retained Upstream Skills

Updated on 2026-09-04:

- `emil-design-eng` and `review-animations`: [emilkowalski/skills](https://github.com/emilkowalski/skills) at `d23d7f8`. Skill bodies and supporting standards match upstream, including its Base UI examples. `review-animations` retains local explicit-only Codex metadata and omits upstream's Claude-only `disable-model-invocation` frontmatter.
- `receiving-code-review`: [obra/superpowers](https://github.com/obra/superpowers) at `b36e082`. Body matches upstream; local UI metadata is retained.

`show-me` is an exact copy of `plugins/show-me/skills/show-me` from [humanlayer/skills](https://github.com/humanlayer/skills) at commit `3c2629142c5d437428269b1b722b08c0b87f574d`. The upstream license is retained at `licenses/humanlayer-skills-LICENSE.txt`. It has no supporting files or package dependencies; it chooses concise visual formats for explaining the current topic.

| Skill | Source Path |
|---|---|
| `receiving-code-review` | `/Users/david/.codex/plugins/cache/openai-curated/superpowers/3fdeeb49/skills/receiving-code-review` |

## Personal Plugins

| Plugin | Source Path |
|---|---|
| `orchestrated-delivery` | `/Users/david/plugins/orchestrated-delivery`; retained identity, now exposes only `codex-thread-manager`. |

Simplified `codex-thread-manager` on 2026-09-08 to reduce dependence on Codex version details. It retains management responsibilities, authorization, the distinction between user-visible tasks and internal subagents, context handoffs, coordination, and evidence-based acceptance. Operation selection is left to the capabilities and instructions available at execution time; the skill contains no tool names, parameters, API recipes, or personal management-project rules.

## Agents

| Agent | File |
|---|---|
| `architect` | `agents/architect.toml` |
| `bug-reproducer` | `agents/bug-reproducer.toml` |
| `code-reviewer` | `agents/code-reviewer.toml` |
| `docs-maintainer` | `agents/docs-maintainer.toml` |
| `docs-researcher` | `agents/docs-researcher.toml` |
| `product-designer` | `agents/product-designer.toml` |
| `security-auditor` | `agents/security-auditor.toml` |

## Portability Notes

- Skill directories are self-contained copies; the harness does not depend on the original source paths at runtime.
- Local sync excludes `.system`, archive directories, plugin caches, and Cloudflare-published skills unless explicitly retained. Retired installed skills live in the sibling `~/.agents/skills-archive/` tree because Codex recursively discovers `SKILL.md` files under `~/.agents/skills`.
- The install script defaults to `~/.agents/skills` so multiple agent tools can consume the same skill directory.
- Agent TOML files are Codex-specific and should be copied to a Codex agents directory when used.
