# Review the tracker pipeline skills after the trial

Status: needs-triage
Not before: 2026-12-13

## Context

On 2026-11-21 the user started a trial of Matt Pocock's issue-tracker workflow in this repository (local markdown under `.scratch/`, set up with `setup-matt-pocock-skills`, `triage` added the same day). Before the trial the user was unsure whether to keep these skills, because none of them had been used:

`setup-matt-pocock-skills`, `to-spec`, `to-tickets`, `triage`, `implement`, `implement-spec`, `wayfinder`, `grill-with-docs`, `code-review`, plus `pr` and `to-questionnaire`.

The problems the trial should solve, in the user's words: ideas get mixed up and lost, the size of a change is hard to control, and context stays in chat where it is hard to find.

## What to decide

After about three weeks, decide for each skill above: keep, or archive under `archive/retired-<date>/` (never delete).

Answer two questions with evidence:

1. Did the workflow get used? Count issues created and closed under `.scratch/`, and commits that reference an issue.
2. Did it help with the three problems above? Ask the user.

## How to measure skill use

The 2026-11-21 baseline was taken this way (Codex 180 sessions, Claude Code 12 sessions since 2026-08-01). Rerun it with a later start date and compare:

```bash
# Codex: sessions that read a skill's SKILL.md with cat or sed
find ~/.codex/sessions -name '*.jsonl' -newermt 2026-11-21 -print0 \
  | xargs -0 grep -lE "(cat|sed -n [^ ]+) [^ \"]*skills/<skill>/SKILL\.md" | wc -l
# Claude Code: sessions that invoked the skill through the Skill tool or a slash command
find ~/.claude/projects -name '*.jsonl' -newermt 2026-11-21 -print0 \
  | xargs -0 grep -lE "\"skill\":\"<skill>\"|<command-name>/<skill><" | wc -l
```

Limits: Codex reads that do not use `cat` or `sed` are missed.

## Done when

- Every skill listed above is marked keep or archive, with the reason recorded in `docs/manifest.md`.
- Archived skills are moved, removed from `upstream-skills.tsv`, the verify script, the installer's retired list, and the README catalog, and the installer has run.
- If the whole workflow is dropped, `AGENTS.md`, `docs/agents/`, and `.scratch/` are also archived or removed by the user's decision.

## Comments
