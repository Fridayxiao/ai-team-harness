# Decide whether to add pstack's benchmark-checklist

Status: needs-triage

## Context

On 2026-11-20 pstack (Cursor's skill pack, `cursor/plugins` repo, `pstack/` path, MIT, commit `aaeb0ea` of 2026-11-19) was reviewed for anything worth adopting. `benchmark-checklist` was the one skill judged worth adopting verbatim. The rest of pstack is Cursor-first, uses multi-model routing, or tells workers not to ask the human, which conflicts with the user's rules.

The user's global instructions say performance work must be based on measurements; this skill would give that rule a concrete procedure.

## What to decide

Add it or not. If added, it is an upstream skill: copied verbatim, never edited.

## Done when

If added:
- `skills/benchmark-checklist/` is a verbatim copy at a recorded commit (`diff -r` against upstream is clean).
- A row `benchmark-checklist	cursor/plugins	pstack/skills/benchmark-checklist	<commit>` is in `upstream-skills.tsv`.
- The verify script, README catalog, manifest, and license notice (`licenses/`) are updated, and the installer has run.

If not added: record the reason here and set `Status: wontfix`.

## Comments
