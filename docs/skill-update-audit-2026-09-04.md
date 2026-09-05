# Skill update audit — 2026-09-04

Scope: all 29 active harness skills; installed copies under `~/.agents/skills` compared separately. No skill content or installation changed by this audit. This is a source/version comparison, not a behavioral evaluation.

## Update candidates

Follow-up: the user approved all three candidates below, and their upstream content was applied on 2026-09-04. Local Codex metadata was retained. The findings below describe the pre-update state.

| Skill | Finding | Recommendation |
|---|---|---|
| receiving-code-review | Upstream replaces a cryptic disagreement signal with direct communication, replaces a CLAUDE.md-specific reference with instruction-file wording, and removes a repetitive conclusion. | Update the upstream body, retaining local metadata. |
| emil-design-eng | Upstream commit 86cf9f7 replaces Radix-specific examples with Base UI and removes the separate Radix example. | Optional alignment; not a demonstrated correctness fix. Preserve Radix guidance if still needed. |
| review-animations | Upstream shifts popover examples toward Base UI and adjusts reviewer wording; local copy also retains an animations.dev citation and explicit-only Codex metadata. | Optional alignment; preserve invocation metadata. |

## No upstream content update needed

| Source snapshot | Skills | Evidence |
|---|---|---|
| mattpocock/skills — 3cca18b368ae95cdbdebbff572ccafa662551015 | code-review, codebase-design, diagnosing-bugs, domain-modeling, grill-with-docs, grilling, handoff, implement, improve-codebase-architecture, prototype, research, setup-matt-pocock-skills, tdd, to-spec, to-tickets, wayfinder | All 16 directories match except the documented removal of Claude-only frontmatter. |
| humanlayer/skills — 3c2629142c5d437428269b1b722b08c0b87f574d | show-me | Exact upstream SKILL.md. |
| Leonxlnx/taste-skill — ccbc156 | design-taste-frontend, redesign-existing-projects | Directory diffs empty; current tree hashes equal the installation lock's recorded hashes. |
| emilkowalski/skills — d23d7f8 | animation-vocabulary | Directory diff empty; current tree hash equals the installation lock's recorded hash. |
| vercel-labs/agent-skills — 063bee9 | web-design-guidelines | Directory diff empty. The skill fetches its rules separately at invocation time. |
| shadcn/improve — 03369ee | codebase-advisor | Upstream improve directory equals the archived source snapshot. Active advisor differences are the intentional local rename, scope, and harness changes. |

The receiving-code-review comparison used obra/superpowers at b36e082 (v6.3.0).

## Locally maintained

`agent-groupchat`, `consultation-brief`, `reuse-opportunity-review`, and `set-goal` have no separately established upstream update feed. No update is inferred for these; this audit does not establish their behavioral quality.

## Installation and provenance findings

Follow-up: `consultation-brief` has now been installed under `~/.agents/skills`; after verifying identical contents, its duplicate under `~/.codex/skills` was removed at the user's request. The inventory findings below record the pre-update state.

- `~/.agents/skills` contains 28 active skills. Every existing directory matches its harness copy (excluding `.DS_Store`).
- `consultation-brief` is present in the harness and under `~/.codex/skills`, but absent from `~/.agents/skills`. This is a missing installation, not an outdated installed skill.
- `~/.agents/.skill-lock.json` is useful for provenance but stale as an inventory: it still names retired/renamed entries such as to-prd, zoom-out, diagnose, and improve. Do not treat its update dates as evidence that manually synchronized skills are stale.
- The harness manifest lists several third-party skills only by a local source path. The lock file supplies the Emil and Taste repository identities used above.

## Reproduce the comparison

Fetch each named upstream snapshot, then run `diff -ru <upstream-skill-directory> <harness-skill-directory>`. Inspect frontmatter and local metadata separately from body changes. For the renamed codebase-advisor, compare upstream against `archive/retired-2026-08-25/skills/improve` first, then inspect the active fork's deliberate changes.

Run `diff -qr --exclude=.DS_Store skills /Users/david/.agents/skills` from the harness. At audit time its only output was `Only in skills: consultation-brief`.
