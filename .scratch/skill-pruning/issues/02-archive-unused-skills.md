# Decide on the other skills that were never used

Status: needs-triage

## Context

A usage count on 2026-11-21 (see issue 01 for the method) found these harness skills unused since 2026-08-01, outside the tracker pipeline covered by issue 01:

`grilling`, `domain-modeling`, `codebase-design`, `tdd`, `teach`, `show-me`, `retro`, `pr-readiness`, `handoff`, `animation-vocabulary`.

Every installed skill's description sits in the context of every turn in both Claude Code and Codex, and the user has to remember it exists. A skill that is never used pays that cost for nothing.

Some of these are called by other skills (first-pass map from `grep` for "call the Skill tool"):

- `grilling` and `domain-modeling`: called by `triage`, `grill-with-docs`, `improve-codebase-architecture`, `wayfinder`.
- `codebase-design`: called by `improve-codebase-architecture` and `tdd`.
- `tdd`: called by `implement`.

Archiving one of these breaks its callers, so decide them together with issue 01.

## What to decide

For each skill: keep or archive. For skills added recently, check the date they entered the harness first; "unused" may only mean "new".

## Done when

- Each skill above is marked keep or archive, with the reason recorded in `docs/manifest.md`.
- No kept skill calls an archived one.
- Archived skills are handled as in issue 01.

## Comments
