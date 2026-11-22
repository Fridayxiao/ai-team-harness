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
