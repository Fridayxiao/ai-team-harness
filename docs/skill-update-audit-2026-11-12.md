# Matt skills sync audit — 2026-11-12

All 23 selected Matt skills were replaced with the upstream directories at [`5863806`](https://github.com/mattpocock/skills/commit/5863806dd4e15c63174bee4e7515a4256792ecfa) (2026-11-12), nine commits after the previous pin `5beb35b`. The selection did not change: upstream promoted no new skill into `engineering` or `productivity`.

## Policy change

At the user's request, the harness no longer edits upstream skills to pass validators. Earlier syncs removed `disable-model-invocation` and `argument-hint` from `SKILL.md` frontmatter because `skill-creator`'s `quick_validate.py` rejects them. Those keys are now kept. A probe skill carrying both keys was listed as available by Codex 0.164.0 (`codex exec`, 2026-11-12), with no load warning. Explicit-only behavior in Codex still comes from each skill's `agents/openai.yaml`.

`review-animations` had the same removal. Its `SKILL.md` was restored to `emilkowalski/skills@d23d7f8`, the version already pinned; its content was not updated.

## Upstream changes picked up

- Sub-agents start with a fresh context window: `code-review`, `codebase-design` (`DESIGN-IT-TWICE.md`), `grilling`, `improve-codebase-architecture`, `research`, `wayfinder`.
- `implement-spec` uses a fresh implementer subagent per ticket.
- `setup-matt-pocock-skills` offers to rename legacy `CONTEXT.md` / `CONTEXT-MAP.md` to `GLOSSARY.md` / `GLOSSARY-MAP.md`, requires a reachable GitHub/GitLab repo, and uses native GitHub issue dependencies for blocking.
- Frontmatter restored in 13 Matt skills: `grill-with-docs`, `handoff`, `implement`, `implement-spec`, `improve-codebase-architecture`, `retro`, `setup-matt-pocock-skills`, `teach`, `to-questionnaire`, `to-spec`, `to-tickets`, `wait-what`, `wayfinder`.
- Unchanged: `diagnosing-bugs`, `domain-modeling`, `pr`, `prototype`, `tdd`, `writing-for-agents`.

## Verification

Every file in the 23 directories matches upstream `5863806` (`diff -rq`, no differences). All third-party skills were also checked against their recorded commits and match: Emil (`d23d7f8`), taste-skill (`3c7017d`), superpowers (`b36e082`), HumanLayer (`3c26291`), Vercel (`1a2c79d`).

## All upstream skills now follow upstream

Later the same day the user asked that every upstream-sourced skill follow its upstream, not only Matt's. `upstream-skills.tsv` now lists each upstream skill's repository, path, and commit, and `scripts/sync-upstream-skills.sh` updates them. The first run changed:

| Skill | From | To | Change |
|---|---|---|---|
| `animation-vocabulary`, `emil-design-eng`, `review-animations` | `d23d7f8` | `emilkowalski/skills@4061b67` | Small wording and Motion 14.2 updates; local `review-animations/agents/openai.yaml` dropped. |
| `design-taste-frontend` | `3c7017d` | `Leonxlnx/taste-skill@f6b7657` | Rewritten as v2.5.1: references, scripts, and ~37 MB of bundled photographs. |
| `receiving-code-review` | `b36e082` | `obra/superpowers@22f0b46` | `SKILL.md` unchanged upstream; local `agents/openai.yaml` dropped. |
| `show-me` | `3c26291` | `humanlayer/skills@4d69d20` | Upstream added an explicit-only `agents/openai.yaml`. |
| `redesign-existing-projects` | `3c7017d` | deleted upstream | Archived under `archive/retired-2026-11-12/`; upstream merged it into `design-taste-frontend`. |

`web-design-guidelines` and all Matt skills were already current. A second sync run reported no changes and left `upstream-skills.tsv` identical. A run with an unreachable repository exited 128 and left `skills/` and the recorded commits unchanged, because the script fetches every repository before replacing anything.

`verify-harness.sh` no longer asserts metadata that upstream owns; it checks local skills' metadata and that every skill listed in `upstream-skills.tsv` exists.
