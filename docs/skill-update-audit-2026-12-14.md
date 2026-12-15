# Upstream skills sync audit — 2026-12-14

`scripts/sync-upstream-skills.sh` updated 17 of the 36 upstream skills. No skill was removed or moved upstream. Unchanged: the six pstack skills (`backnotprop/pstack`), `design-taste-frontend`, `receiving-code-review`, `show-me`, and the Matt skills not listed below.

| Source | From | To | Skills |
|---|---|---|---|
| `mattpocock/skills` | `5863806` | `dc4eb4d` | `code-review`, `domain-modeling`, `grilling`, `handoff`, `implement`, `implement-spec`, `improve-codebase-architecture`, `prototype`, `retro`, `setup-matt-pocock-skills`, `tdd`, `teach`, `to-tickets`, `wayfinder` |
| `emilkowalski/skills` | `4061b67` | `8660ace` | `animation-vocabulary`, `emil-design-eng` |
| `vercel-labs/agent-skills` | `1a2c79d` | `18e8440` | `web-design-guidelines` |

## Changes that affect how the skills run

- `implement-spec` delegates all hands-on work, including debugging, to fresh-context subagents; under the global instructions those go through the `teams` skill.
- `implement` commits before calling `code-review` instead of after, commits review fixes on top, and fetches a ticket's spec along with the ticket.
- `tdd` adds mock drift: a boundary mock must take its behaviour from an independent source (a recorded response, the dependency's docs or types, a contract test).
- `grilling` dropped the rule that only questions downstream of a running fact lookup wait for it, and its done criterion adds "every fact looked up".
- `code-review` diffs against the merge-base with `git diff --merge-base <fixed-point>` and includes untracked files, so it now reviews uncommitted work too.
- `implement-spec` rewrites the draft PR body and posts the review reports on it before marking it ready.
- `improve-codebase-architecture` calls `domain-modeling` alongside `grilling` once the user picks a candidate.
- `handoff` dates the document and tells the next agent to recheck any state before acting on it.
- `domain-modeling` now says that when a decision changes, write a new ADR, list the old approach under Considered Options, and delete the old ADR ("Git keeps it"). This conflicts with the global Project Knowledge rule to mark superseded decisions; the global instructions take precedence over skills. Glossary definitions bold the other terms they mention.
- `teach` dropped its own `GLOSSARY-FORMAT.md`; no harness skill referenced it.
- `web-design-guidelines` 1.1.0 bundles the rules in `references/command.md`, pinned to `vercel-labs/web-interface-guidelines@434b7f9`, and no longer fetches them at run time.
- `animation-vocabulary` and `emil-design-eng` answer a request attached to the invocation directly instead of first printing an intro; `emil-design-eng` keeps the Before / After / Why review table.

## Verification

See the commit that adds this file for the `git diff` of every change. A second sync run reported no changes, `verify-harness.sh` passed, and the installer copied the updated skills.
