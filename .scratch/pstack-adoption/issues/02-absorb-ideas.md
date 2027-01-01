# Decide which pstack ideas to absorb into the global instructions or the codex skill

Status: needs-triage

## Context

The 2026-11-20 pstack review found four ideas worth absorbing as wording, not as skills:

1. **Evidence ladder** (from `blast-radius`): rank how strong the evidence for a claim is. Reread pstack's `blast-radius` for its actual levels before proposing wording.
2. **Adversarial review** (in the style of `interrogate`): ask Codex to attack a plan or change instead of reviewing it neutrally.
3. **Attack the premise**: after two failed fixes, stop and test the premise the fixes share.
4. **Fix recurring mistakes at the highest level** (from `correct`): architecture first, then types, then lint, then tests, then docs.

Since then the `## First Principles` section was added to `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` on 2026-11-21. Its third rule applies the approach "when work is repeatedly stuck", which partly covers idea 3. Check that overlap before adding anything.

## What to decide

For each idea: absorb it (and where: global instructions, the `codex` skill, or `diagnosing-bugs`) or drop it. The agent shows the exact proposed wording to the user before editing any file.

## Done when

- Each idea is marked absorb or drop.
- Absorbed wording is in the installed files and copied back to `instructions/` (for global instructions) or edited in `skills/` and installed (for skills).

## Comments

2026-11-30: pstack rechecked at `8377190`; `blast-radius`, `interrogate`, `correct`, `principle-attack-the-premise`, and `benchmark-checklist` are unchanged since `aaeb0ea`. The user added `reframe` and `unslop` as verbatim upstream skills. For idea 2 the user now leans toward pstack's `interrogate` as a whole skill. It cannot be copied verbatim (it needs pstack's `arena`, Cursor subagent types, and `~/.cursor/rules/pstack-models.mdc`), so it would be a local adaptation: Claude restates the intent and confirms it with the user, adversaries each run in their own worktree with the uncommitted changes applied, Claude reruns every reported command and keeps only findings whose output shows a failure against the intent, and the skill reports without fixing. Still open: which adversaries run (one Claude subagent plus one Codex job, two Codex jobs at different levels, or both). On 2026-12-01 the user excluded writing and discussion from Codex delegation; adversarial review is not writing or discussion, so adversaries default to Codex, and a Claude subagent would be added only for a second vendor. Ideas 1, 3, and 4 are unchanged.

2027-01-01: Idea 1: the user added `blast-radius` itself, so the evidence ladder is available there and no separate wording was added. Idea 2: absorbed as the adversarial reviewer role in the `teams` skill; `interrogate` was not added. Idea 4: the user added `correct` itself. Idea 3 (attack the premise) is still undecided.
