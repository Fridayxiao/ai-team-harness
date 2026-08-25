# Harness Manifest

Date captured: 2026-08-25

## Local Source Snapshots

These harness copies originate from local user-level sources or retained local bundles.

| Skill | Source Path |
|---|---|
| `agent-groupchat` | Authored in this harness on 2026-08-14; append-only shared board (`scripts/groupchat.sh`) for concurrently running coding agents. |
| `animation-vocabulary` | `/Users/david/.agents/skills/animation-vocabulary` |
| `codebase-advisor` | Derived from the archived `improve`; renamed, made explicit-only, and bounded away from Matt's architecture-only `improve-codebase-architecture`. |
| `design-taste-frontend` | `/Users/david/.agents/skills/design-taste-frontend` |
| `emil-design-eng` | `/Users/david/.agents/skills/emil-design-eng` |
| `musk-5-step` | `/Users/david/.agents/skills/musk-5-step` |
| `redesign-existing-projects` | `/Users/david/.agents/skills/redesign-existing-projects` |
| `reuse-opportunity-review` | `/Users/david/.agents/skills/reuse-opportunity-review` |
| `review-animations` | `/Users/david/.agents/skills/review-animations` |
| `set-goal` | Local skill strengthened on 2026-08-25 with core-focus review and a stagnation gate for long-running goals; installed to `/Users/david/.agents/skills/set-goal`. |
| `web-design-guidelines` | `/Users/david/.agents/skills/web-design-guidelines` |

## Matt Pocock Upstream Skills

Upstream repository: [`mattpocock/skills`](https://github.com/mattpocock/skills)

- Branch: `main`
- Commit: [`6654f6b60cd9d5be8b54c6fafe44346dabeb3b76`](https://github.com/mattpocock/skills/commit/6654f6b60cd9d5be8b54c6fafe44346dabeb3b76)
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
| `to-spec` | `skills/engineering/to-spec` | Upstream copy with Claude-only frontmatter removed. |
| `to-tickets` | `skills/engineering/to-tickets` | Upstream copy with Claude-only frontmatter removed. |
| `wayfinder` | `skills/engineering/wayfinder` | Upstream copy with Claude-only frontmatter removed. |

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

| Skill | Source Path |
|---|---|
| `receiving-code-review` | `/Users/david/.codex/plugins/cache/openai-curated/superpowers/3fdeeb49/skills/receiving-code-review` |

## Personal Plugins

| Plugin | Source Path |
|---|---|
| `orchestrated-delivery` | `/Users/david/plugins/orchestrated-delivery`; retained identity, now exposes only `codex-thread-manager`. |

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
| `test-engineer` | `agents/test-engineer.toml` |

## Portability Notes

- Skill directories are self-contained copies; the harness does not depend on the original source paths at runtime.
- Local sync excludes `.system`, archive directories, plugin caches, and Cloudflare-published skills unless explicitly retained. Retired installed skills live in the sibling `~/.agents/skills-archive/` tree because Codex recursively discovers `SKILL.md` files under `~/.agents/skills`.
- The install script defaults to `~/.agents/skills` so multiple agent tools can consume the same skill directory.
- Agent TOML files are Codex-specific and should be copied to a Codex agents directory when used.
